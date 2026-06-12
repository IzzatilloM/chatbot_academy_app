"""Root URL configuration for ChatBot Academy.

All API routes are versioned under /api/v1/. Each app owns its own
url module which is included here.
"""
from django.conf import settings
from django.conf.urls.static import static
from django.contrib import admin
from django.urls import include, path
from drf_spectacular.views import (
    SpectacularAPIView,
    SpectacularSwaggerView,
)

api_v1_patterns = [
    path("auth/", include("apps.users.urls")),
    path("courses/", include("apps.courses.urls")),
    path("assistant/", include("apps.assistant.urls")),
]

urlpatterns = [
    path("admin/", admin.site.urls),
    # Versioned API
    path("api/v1/", include((api_v1_patterns, "v1"), namespace="v1")),
    # OpenAPI schema + Swagger UI
    path("api/schema/", SpectacularAPIView.as_view(), name="schema"),
    path(
        "api/docs/",
        SpectacularSwaggerView.as_view(url_name="schema"),
        name="swagger-ui",
    ),
]

# Serve uploaded media files through Django in development only.
if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
