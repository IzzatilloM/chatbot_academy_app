from django.contrib import admin

from .models import (
    Category,
    Certificate,
    Course,
    Enrollment,
    Lesson,
    Payment,
    Review,
)


class LessonInline(admin.TabularInline):
    model = Lesson
    extra = 1
    fields = ("order", "title", "youtube_video_id", "duration_seconds", "is_preview")


@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    list_display = ("name", "slug", "order", "color")
    prepopulated_fields = {"slug": ("name",)}


@admin.register(Course)
class CourseAdmin(admin.ModelAdmin):
    list_display = ("title", "category", "difficulty", "is_free", "is_featured", "price")
    list_filter = ("difficulty", "is_free", "is_featured", "category")
    search_fields = ("title", "description")
    prepopulated_fields = {"slug": ("title",)}
    inlines = [LessonInline]


@admin.register(Review)
class ReviewAdmin(admin.ModelAdmin):
    list_display = ("course", "user", "rating", "created_at")
    list_filter = ("rating",)


@admin.register(Enrollment)
class EnrollmentAdmin(admin.ModelAdmin):
    list_display = ("user", "course", "progress_percentage", "certificate_issued")
    list_filter = ("certificate_issued",)


@admin.register(Payment)
class PaymentAdmin(admin.ModelAdmin):
    list_display = ("user", "course", "amount", "method", "status", "created_at")
    list_filter = ("status", "method")
    search_fields = ("transaction_id", "user__email", "course__title")


@admin.register(Certificate)
class CertificateAdmin(admin.ModelAdmin):
    list_display = ("certificate_number", "user", "course", "issued_at")
    search_fields = ("certificate_number", "user__email", "course__title")
    readonly_fields = ("certificate_number", "issued_at")
