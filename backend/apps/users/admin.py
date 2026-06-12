from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin
from django.utils.translation import gettext_lazy as _

from .models import User


@admin.register(User)
class UserAdmin(BaseUserAdmin):
    ordering = ("-created_at",)
    list_display = ("email", "username", "full_name", "is_premium", "streak_days", "is_staff")
    list_filter = ("is_premium", "is_staff", "is_superuser", "is_active")
    search_fields = ("email", "username", "full_name", "telegram_id")
    readonly_fields = ("created_at", "updated_at", "last_active", "last_login")

    fieldsets = (
        (None, {"fields": ("email", "username", "password")}),
        (_("Profile"), {"fields": ("full_name", "avatar", "bio")}),
        (_("Social"), {"fields": ("telegram_id", "google_id")}),
        (_("Gamification"), {"fields": ("is_premium", "xp", "streak_days", "last_active")}),
        (_("Permissions"), {"fields": ("is_active", "is_staff", "is_superuser", "groups", "user_permissions")}),
        (_("Timestamps"), {"fields": ("created_at", "updated_at", "last_login")}),
    )
    add_fieldsets = (
        (
            None,
            {
                "classes": ("wide",),
                "fields": ("email", "username", "password1", "password2"),
            },
        ),
    )
