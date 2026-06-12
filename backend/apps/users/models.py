"""Custom user model for ChatBot Academy.

Authentication is email-based. Social identity columns (telegram_id,
google_id) let the same account link multiple OAuth providers. Gamification
fields (streak_days, xp) live here because they are read on almost every
request and benefit from being on the user row.
"""
from datetime import timedelta

from django.contrib.auth.models import AbstractBaseUser, PermissionsMixin
from django.db import models
from django.utils import timezone
from django.utils.translation import gettext_lazy as _

from .managers import UserManager


class User(AbstractBaseUser, PermissionsMixin):
    """Application user."""

    email = models.EmailField(_("email address"), unique=True)
    username = models.CharField(_("username"), max_length=50, unique=True)
    full_name = models.CharField(_("full name"), max_length=150, blank=True)
    avatar = models.ImageField(upload_to="avatars/", blank=True, null=True)
    bio = models.TextField(blank=True)

    # Social / OAuth identities (nullable + unique so accounts can link them).
    telegram_id = models.BigIntegerField(unique=True, null=True, blank=True)
    google_id = models.CharField(max_length=255, unique=True, null=True, blank=True)

    # Gamification.
    is_premium = models.BooleanField(default=False)
    xp = models.PositiveIntegerField(default=0)
    streak_days = models.PositiveIntegerField(default=0)
    last_active = models.DateTimeField(null=True, blank=True)

    # Django auth bookkeeping.
    is_active = models.BooleanField(default=True)
    is_staff = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    objects = UserManager()

    USERNAME_FIELD = "email"
    REQUIRED_FIELDS = ["username"]

    class Meta:
        verbose_name = _("user")
        verbose_name_plural = _("users")
        ordering = ["-created_at"]

    def __str__(self):
        return self.email

    @property
    def avatar_url(self):
        """Absolute-ish avatar path or None (serialised to a full URL in DRF)."""
        return self.avatar.url if self.avatar else None

    def touch_streak(self):
        """Update the daily login streak.

        Called on each authenticated session start. If the last activity was
        yesterday the streak increments; a gap of >1 day resets it to 1.
        """
        today = timezone.now().date()
        if self.last_active:
            delta = today - self.last_active.date()
            if delta == timedelta(days=1):
                self.streak_days += 1
            elif delta > timedelta(days=1):
                self.streak_days = 1
            # delta == 0 -> same day, leave streak unchanged.
        else:
            self.streak_days = 1
        self.last_active = timezone.now()
        self.save(update_fields=["streak_days", "last_active"])
