"""Serializers for the course catalogue."""
from rest_framework import serializers

from apps.users.serializers import UserSerializer

from .models import (
    Category,
    Certificate,
    Course,
    Enrollment,
    Lesson,
    Payment,
    Review,
)


def user_has_course_access(user, course):
    """True when the user may watch the full (non-preview) curriculum.

    Free courses unlock on enrollment; paid courses require a completed
    payment. Anonymous users never have full access.
    """
    if not user or not user.is_authenticated:
        return False
    if course.is_free:
        return Enrollment.objects.filter(user=user, course=course).exists()
    return Payment.objects.filter(
        user=user, course=course, status="completed"
    ).exists()


class CategorySerializer(serializers.ModelSerializer):
    courses_count = serializers.IntegerField(source="courses.count", read_only=True)

    class Meta:
        model = Category
        fields = ("id", "name", "slug", "icon", "color", "order", "courses_count")


class LessonSerializer(serializers.ModelSerializer):
    """Curriculum item. The video id is withheld for locked lessons so the
    paywall cannot be bypassed by reading the API directly."""

    is_locked = serializers.SerializerMethodField()
    youtube_video_id = serializers.SerializerMethodField()
    duration_label = serializers.SerializerMethodField()

    class Meta:
        model = Lesson
        fields = (
            "id",
            "title",
            "youtube_video_id",
            "duration_seconds",
            "duration_label",
            "order",
            "is_preview",
            "is_locked",
            "resources",
        )

    def _has_access(self, obj):
        request = self.context.get("request")
        user = getattr(request, "user", None)
        return user_has_course_access(user, obj.course)

    def get_is_locked(self, obj):
        return not (obj.is_preview or self._has_access(obj))

    def get_youtube_video_id(self, obj):
        if obj.is_preview or self._has_access(obj):
            return obj.youtube_video_id
        return ""

    def get_duration_label(self, obj):
        h, rem = divmod(obj.duration_seconds, 3600)
        m, s = divmod(rem, 60)
        return f"{h}:{m:02d}:{s:02d}" if h else f"{m}:{s:02d}"


class ReviewSerializer(serializers.ModelSerializer):
    user = UserSerializer(read_only=True)

    class Meta:
        model = Review
        fields = ("id", "user", "rating", "comment", "created_at")
        read_only_fields = ("id", "user", "created_at")


class CourseListSerializer(serializers.ModelSerializer):
    """Compact representation for catalogue grids and carousels."""

    category = CategorySerializer(read_only=True)
    instructor_name = serializers.CharField(
        source="instructor.full_name", read_only=True, default=""
    )
    average_rating = serializers.FloatField(read_only=True)
    reviews_count = serializers.IntegerField(read_only=True)
    lessons_count = serializers.IntegerField(read_only=True)
    total_duration_seconds = serializers.IntegerField(read_only=True)

    class Meta:
        model = Course
        fields = (
            "id",
            "title",
            "slug",
            "thumbnail",
            "category",
            "instructor_name",
            "price",
            "is_free",
            "is_featured",
            "difficulty",
            "average_rating",
            "reviews_count",
            "lessons_count",
            "total_duration_seconds",
        )


class CourseDetailSerializer(CourseListSerializer):
    """Full course payload including curriculum and instructor."""

    instructor = UserSerializer(read_only=True)
    lessons = serializers.SerializerMethodField()
    reviews = ReviewSerializer(many=True, read_only=True)
    is_enrolled = serializers.SerializerMethodField()
    has_access = serializers.SerializerMethodField()
    progress_percentage = serializers.SerializerMethodField()
    completed_lessons = serializers.SerializerMethodField()

    class Meta(CourseListSerializer.Meta):
        fields = CourseListSerializer.Meta.fields + (
            "description",
            "trailer_youtube_id",
            "youtube_playlist_id",
            "telegram_channel_link",
            "instagram_profile",
            "instructor",
            "lessons",
            "reviews",
            "is_enrolled",
            "has_access",
            "progress_percentage",
            "completed_lessons",
            "created_at",
        )

    def get_lessons(self, obj):
        return LessonSerializer(
            obj.lessons.all(), many=True, context=self.context
        ).data

    def _enrollment(self, obj):
        request = self.context.get("request")
        user = getattr(request, "user", None)
        if not user or not user.is_authenticated:
            return None
        return Enrollment.objects.filter(user=user, course=obj).first()

    def get_is_enrolled(self, obj):
        return self._enrollment(obj) is not None

    def get_has_access(self, obj):
        request = self.context.get("request")
        return user_has_course_access(getattr(request, "user", None), obj)

    def get_progress_percentage(self, obj):
        enrollment = self._enrollment(obj)
        return enrollment.progress_percentage if enrollment else 0

    def get_completed_lessons(self, obj):
        enrollment = self._enrollment(obj)
        return enrollment.completed_lessons if enrollment else []


class EnrollmentSerializer(serializers.ModelSerializer):
    course = CourseListSerializer(read_only=True)

    class Meta:
        model = Enrollment
        fields = (
            "id",
            "course",
            "progress_percentage",
            "completed_lessons",
            "certificate_issued",
            "enrolled_at",
            "completed_at",
        )
        read_only_fields = fields


class PaymentSerializer(serializers.ModelSerializer):
    course = CourseListSerializer(read_only=True)

    class Meta:
        model = Payment
        fields = (
            "id",
            "course",
            "amount",
            "method",
            "status",
            "transaction_id",
            "created_at",
            "paid_at",
        )
        read_only_fields = fields


class CertificateSerializer(serializers.ModelSerializer):
    course_title = serializers.CharField(source="course.title", read_only=True)
    course_slug = serializers.CharField(source="course.slug", read_only=True)
    category_name = serializers.CharField(
        source="course.category.name", read_only=True, default=""
    )
    instructor_name = serializers.CharField(
        source="course.instructor.full_name", read_only=True, default=""
    )
    recipient_name = serializers.SerializerMethodField()
    lessons_count = serializers.IntegerField(
        source="course.lessons_count", read_only=True
    )

    class Meta:
        model = Certificate
        fields = (
            "id",
            "certificate_number",
            "course_title",
            "course_slug",
            "category_name",
            "instructor_name",
            "recipient_name",
            "lessons_count",
            "issued_at",
        )

    def get_recipient_name(self, obj):
        return obj.user.full_name or obj.user.username
