"""Serializers for registration, profile and JWT auth."""
from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password
from rest_framework import serializers
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer

User = get_user_model()


class UserSerializer(serializers.ModelSerializer):
    """Public-facing representation of a user."""

    avatar = serializers.ImageField(read_only=True)
    stats = serializers.SerializerMethodField()
    level = serializers.SerializerMethodField()

    class Meta:
        model = User
        fields = (
            "id",
            "email",
            "username",
            "full_name",
            "avatar",
            "bio",
            "is_premium",
            "xp",
            "level",
            "streak_days",
            "stats",
            "created_at",
        )
        read_only_fields = (
            "id",
            "email",
            "is_premium",
            "xp",
            "streak_days",
            "created_at",
        )

    def get_level(self, obj):
        # Simple gamification curve: every 500 XP is a level.
        return obj.xp // 500 + 1

    def get_stats(self, obj):
        """Learning counters surfaced on the profile screen.

        Computed lazily so the lightweight auth/login payload doesn't change
        shape, while the profile screen gets everything in one request.
        """
        from apps.courses.models import Certificate, Enrollment

        enrollments = Enrollment.objects.filter(user=obj)
        return {
            "enrolled_courses": enrollments.count(),
            "completed_courses": enrollments.filter(
                completed_at__isnull=False
            ).count(),
            "in_progress_courses": enrollments.filter(
                completed_at__isnull=True
            ).count(),
            "certificates": Certificate.objects.filter(user=obj).count(),
        }


class RegisterSerializer(serializers.ModelSerializer):
    """Validate and create a new account with a hashed password."""

    password = serializers.CharField(
        write_only=True, required=True, validators=[validate_password], min_length=8
    )
    password_confirm = serializers.CharField(write_only=True, required=True)

    class Meta:
        model = User
        fields = ("email", "username", "full_name", "password", "password_confirm")

    def validate(self, attrs):
        if attrs["password"] != attrs["password_confirm"]:
            raise serializers.ValidationError(
                {"password_confirm": "Passwords do not match."}
            )
        return attrs

    def create(self, validated_data):
        validated_data.pop("password_confirm")
        password = validated_data.pop("password")
        user = User(**validated_data)
        user.set_password(password)
        user.save()
        return user


class EmailTokenObtainPairSerializer(TokenObtainPairSerializer):
    """JWT login that also returns the serialised user object.

    SimpleJWT already uses ``USERNAME_FIELD`` (email) as the login field;
    we extend the response so the client gets the profile in one round trip.
    """

    @classmethod
    def get_token(cls, user):
        token = super().get_token(user)
        # Embed lightweight claims used by the mobile client for UI gating.
        token["email"] = user.email
        token["is_premium"] = user.is_premium
        return token

    def validate(self, attrs):
        data = super().validate(attrs)
        # Refresh streak on every successful login.
        self.user.touch_streak()
        data["user"] = UserSerializer(self.user, context=self.context).data
        return data
