"""Assistant routes mounted under /api/v1/assistant/."""
from django.urls import include, path
from rest_framework.routers import DefaultRouter

from .views import (
    BotProjectViewSet,
    ProjectTemplateViewSet,
    TutorThreadViewSet,
)

app_name = "assistant"

router = DefaultRouter()
router.register("templates", ProjectTemplateViewSet, basename="template")
router.register("tutor/threads", TutorThreadViewSet, basename="tutor-thread")
router.register("projects", BotProjectViewSet, basename="bot-project")

urlpatterns = [
    path("", include(router.urls)),
]
