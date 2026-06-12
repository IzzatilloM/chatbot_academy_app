"""Development settings: SQLite, permissive CORS, browsable API."""
from .base import *  # noqa: F401,F403
from .base import REST_FRAMEWORK

DEBUG = True

# Allow the Flutter web app (and any local client) to call the API during dev.
CORS_ALLOW_ALL_ORIGINS = True

# Enable the DRF browsable API renderer locally for quick manual testing.
REST_FRAMEWORK["DEFAULT_RENDERER_CLASSES"] = (
    "rest_framework.renderers.JSONRenderer",
    "rest_framework.renderers.BrowsableAPIRenderer",
)

# Print emails (e.g. password reset / OTP) to the console in development.
EMAIL_BACKEND = "django.core.mail.backends.console.EmailBackend"
