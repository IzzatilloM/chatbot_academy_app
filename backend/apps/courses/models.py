"""Course catalogue domain models.

A Course belongs to a Category and contains ordered Lessons. Each Lesson
points at a YouTube video id (videos are not re-hosted). Enrollment tracks a
user's progress through a course; Review holds 1-5 star ratings.
"""
from django.conf import settings
from django.db import models
from django.utils.text import slugify
from django.utils.translation import gettext_lazy as _


class Difficulty(models.TextChoices):
    BEGINNER = "beginner", _("Beginner")
    INTERMEDIATE = "intermediate", _("Intermediate")
    ADVANCED = "advanced", _("Advanced")


class Category(models.Model):
    name = models.CharField(max_length=80, unique=True)
    slug = models.SlugField(max_length=90, unique=True, blank=True)
    icon = models.CharField(
        max_length=40, blank=True, help_text="Icon name resolved on the client."
    )
    color = models.CharField(max_length=9, default="#6C63FF")
    order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        verbose_name_plural = "categories"
        ordering = ["order", "name"]

    def __str__(self):
        return self.name

    def save(self, *args, **kwargs):
        if not self.slug:
            self.slug = slugify(self.name)
        super().save(*args, **kwargs)


class Course(models.Model):
    title = models.CharField(max_length=160)
    slug = models.SlugField(max_length=180, unique=True, blank=True)
    description = models.TextField(blank=True)
    category = models.ForeignKey(
        Category, on_delete=models.SET_NULL, null=True, related_name="courses"
    )
    instructor = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="taught_courses",
    )

    thumbnail = models.ImageField(upload_to="courses/thumbnails/", blank=True, null=True)
    trailer_youtube_id = models.CharField(max_length=20, blank=True)

    price = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    is_free = models.BooleanField(default=True)
    is_featured = models.BooleanField(default=False)
    difficulty = models.CharField(
        max_length=20, choices=Difficulty.choices, default=Difficulty.BEGINNER
    )

    # Social integration links surfaced in the course detail screen.
    youtube_playlist_id = models.CharField(max_length=64, blank=True)
    telegram_channel_link = models.URLField(blank=True)
    instagram_profile = models.CharField(max_length=64, blank=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-is_featured", "-created_at"]
        indexes = [models.Index(fields=["slug"]), models.Index(fields=["difficulty"])]

    def __str__(self):
        return self.title

    def save(self, *args, **kwargs):
        if not self.slug:
            self.slug = slugify(self.title)[:180]
        super().save(*args, **kwargs)

    @property
    def lessons_count(self):
        return self.lessons.count()

    @property
    def total_duration_seconds(self):
        return self.lessons.aggregate(total=models.Sum("duration_seconds"))["total"] or 0

    @property
    def average_rating(self):
        return round(self.reviews.aggregate(avg=models.Avg("rating"))["avg"] or 0, 1)

    @property
    def reviews_count(self):
        return self.reviews.count()


class Lesson(models.Model):
    course = models.ForeignKey(Course, on_delete=models.CASCADE, related_name="lessons")
    title = models.CharField(max_length=160)
    youtube_video_id = models.CharField(max_length=20)
    duration_seconds = models.PositiveIntegerField(default=0)
    order = models.PositiveSmallIntegerField(default=0)
    is_preview = models.BooleanField(
        default=False, help_text="Free preview lessons are watchable without enrolling."
    )
    resources = models.JSONField(default=list, blank=True)
    transcript = models.TextField(blank=True)

    class Meta:
        ordering = ["course", "order"]
        unique_together = ("course", "order")

    def __str__(self):
        return f"{self.course.title} · {self.order}. {self.title}"


class Review(models.Model):
    course = models.ForeignKey(Course, on_delete=models.CASCADE, related_name="reviews")
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="reviews"
    )
    rating = models.PositiveSmallIntegerField(default=5)
    comment = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]
        unique_together = ("course", "user")  # one review per user per course

    def __str__(self):
        return f"{self.user} → {self.course} ({self.rating}★)"


class Enrollment(models.Model):
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="enrollments"
    )
    course = models.ForeignKey(
        Course, on_delete=models.CASCADE, related_name="enrollments"
    )
    progress_percentage = models.PositiveSmallIntegerField(default=0)
    completed_lessons = models.JSONField(default=list, blank=True)
    certificate_issued = models.BooleanField(default=False)
    enrolled_at = models.DateTimeField(auto_now_add=True)
    completed_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        unique_together = ("user", "course")
        ordering = ["-enrolled_at"]

    def __str__(self):
        return f"{self.user} ⟶ {self.course} ({self.progress_percentage}%)"

    def recalculate_progress(self):
        """Recompute progress from completed_lessons against total lessons.

        When the course reaches 100% the completion timestamp is stamped and a
        Certificate is issued (idempotently) so the "My certificates" screen has
        something to show.
        """
        total = self.course.lessons_count
        done = len(self.completed_lessons)
        self.progress_percentage = round(done / total * 100) if total else 0
        if self.progress_percentage >= 100 and not self.completed_at:
            from django.utils import timezone

            self.completed_at = timezone.now()
        self.save(update_fields=["progress_percentage", "completed_at"])
        if self.progress_percentage >= 100:
            self.issue_certificate()

    def issue_certificate(self):
        """Create the completion Certificate once, marking the flag on success."""
        certificate, _created = Certificate.objects.get_or_create(
            user=self.user, course=self.course
        )
        if not self.certificate_issued:
            self.certificate_issued = True
            self.save(update_fields=["certificate_issued"])
        return certificate


class PaymentStatus(models.TextChoices):
    PENDING = "pending", _("Pending")
    COMPLETED = "completed", _("Completed")
    FAILED = "failed", _("Failed")
    REFUNDED = "refunded", _("Refunded")


class Payment(models.Model):
    """A purchase that unlocks a paid course for a user.

    The checkout endpoint creates a COMPLETED payment (the demo runs without a
    real gateway). Course access is granted only when a matching completed
    payment exists, so `is_free=False` courses stay locked until paid.
    """

    METHOD_CHOICES = [
        ("card", "Bank card"),
        ("payme", "Payme"),
        ("click", "Click"),
        ("free", "Free"),
    ]

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="payments"
    )
    course = models.ForeignKey(
        Course, on_delete=models.CASCADE, related_name="payments"
    )
    amount = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    method = models.CharField(max_length=10, choices=METHOD_CHOICES, default="card")
    status = models.CharField(
        max_length=12, choices=PaymentStatus.choices, default=PaymentStatus.PENDING
    )
    transaction_id = models.CharField(max_length=64, unique=True)
    created_at = models.DateTimeField(auto_now_add=True)
    paid_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        ordering = ["-created_at"]
        indexes = [models.Index(fields=["user", "course", "status"])]

    def __str__(self):
        return f"{self.user} · {self.course} · {self.status}"


class Certificate(models.Model):
    """A completion certificate, one per (user, course).

    The certificate number is a stable, human-readable identifier rendered on
    the certificate card and used for public verification.
    """

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="certificates"
    )
    course = models.ForeignKey(
        Course, on_delete=models.CASCADE, related_name="certificates"
    )
    certificate_number = models.CharField(max_length=32, unique=True, blank=True)
    issued_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ("user", "course")
        ordering = ["-issued_at"]

    def __str__(self):
        return f"{self.certificate_number} · {self.user} · {self.course}"

    def save(self, *args, **kwargs):
        if not self.certificate_number:
            # CBA-YYYY-XXXXXX — readable and unique enough for verification.
            import uuid

            from django.utils import timezone

            year = timezone.now().year
            suffix = uuid.uuid4().hex[:6].upper()
            self.certificate_number = f"CBA-{year}-{suffix}"
        super().save(*args, **kwargs)
