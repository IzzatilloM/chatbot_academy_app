"""Course routes mounted under /api/v1/courses/ (and aliases)."""
from django.urls import include, path
from rest_framework.routers import DefaultRouter

from .views import (
    CategoryViewSet,
    CertificateViewSet,
    CourseViewSet,
    EnrollmentViewSet,
    PaymentViewSet,
)

app_name = "courses"

router = DefaultRouter()
router.register("categories", CategoryViewSet, basename="category")
router.register("enrollments", EnrollmentViewSet, basename="enrollment")
router.register("certificates", CertificateViewSet, basename="certificate")
router.register("payments", PaymentViewSet, basename="payment")
# Courses registered last with an empty prefix so /courses/ is the list root.
router.register("", CourseViewSet, basename="course")

urlpatterns = [
    path("", include(router.urls)),
]
