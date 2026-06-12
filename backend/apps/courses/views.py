"""ViewSets for categories, courses, enrollments, payments and certificates."""
import uuid

from django.utils import timezone
from drf_spectacular.utils import extend_schema
from rest_framework import permissions, status, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response

from .models import (
    Category,
    Certificate,
    Course,
    Enrollment,
    Lesson,
    Payment,
    Review,
)
from .serializers import (
    CategorySerializer,
    CertificateSerializer,
    CourseDetailSerializer,
    CourseListSerializer,
    EnrollmentSerializer,
    LessonSerializer,
    PaymentSerializer,
    ReviewSerializer,
    user_has_course_access,
)


@extend_schema(tags=["courses"])
class CategoryViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Category.objects.all()
    serializer_class = CategorySerializer
    permission_classes = [permissions.AllowAny]
    lookup_field = "slug"


@extend_schema(tags=["courses"])
class CourseViewSet(viewsets.ReadOnlyModelViewSet):
    """Catalogue browsing (public) plus enroll / pay / progress (authenticated)."""

    lookup_field = "slug"
    permission_classes = [permissions.AllowAny]
    filterset_fields = ["category__slug", "difficulty", "is_free", "is_featured"]
    search_fields = ["title", "description"]
    ordering_fields = ["created_at", "price"]

    def get_queryset(self):
        # select_related/prefetch_related keep the property-based aggregates
        # (average_rating, lessons_count, reviews_count) from exploding into
        # large N+1 query counts on the catalogue and detail screens.
        return (
            Course.objects.select_related("category", "instructor")
            .prefetch_related("lessons", "reviews", "reviews__user")
            .all()
        )

    def get_serializer_class(self):
        if self.action == "retrieve":
            return CourseDetailSerializer
        return CourseListSerializer

    @action(detail=True, methods=["get"])
    def lessons(self, request, slug=None):
        """GET /courses/{slug}/lessons/ — ordered curriculum (locked-aware)."""
        course = self.get_object()
        serializer = LessonSerializer(
            course.lessons.all(), many=True, context={"request": request}
        )
        return Response(serializer.data)

    @action(
        detail=True,
        methods=["post"],
        permission_classes=[permissions.IsAuthenticated],
    )
    def enroll(self, request, slug=None):
        """POST /courses/{slug}/enroll/ — idempotent enrollment.

        Paid courses are gated: enrolling without a completed payment returns
        402 so the client can route the user to checkout.
        """
        course = self.get_object()
        if not course.is_free and not user_has_course_access(request.user, course):
            return Response(
                {
                    "detail": "Bu kurs pullik. Avval to'lovni amalga oshiring.",
                    "requires_payment": True,
                    "price": course.price,
                },
                status=status.HTTP_402_PAYMENT_REQUIRED,
            )
        enrollment, created = Enrollment.objects.get_or_create(
            user=request.user, course=course
        )
        serializer = EnrollmentSerializer(enrollment, context={"request": request})
        return Response(
            serializer.data,
            status=status.HTTP_201_CREATED if created else status.HTTP_200_OK,
        )

    @action(
        detail=True,
        methods=["post"],
        permission_classes=[permissions.IsAuthenticated],
    )
    def checkout(self, request, slug=None):
        """POST /courses/{slug}/checkout/ — mock purchase that unlocks a course.

        Body: {"method": "card" | "payme" | "click"}. Records a COMPLETED
        Payment (no real gateway in the demo) and auto-enrolls the user.
        """
        course = self.get_object()
        if course.is_free:
            return Response(
                {"detail": "Bu kurs bepul, to'lov talab qilinmaydi."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        method = request.data.get("method", "card")
        if method not in dict(Payment.METHOD_CHOICES):
            method = "card"

        payment = Payment.objects.create(
            user=request.user,
            course=course,
            amount=course.price,
            method=method,
            status="completed",
            transaction_id=uuid.uuid4().hex,
            paid_at=timezone.now(),
        )
        # Unlock immediately by creating the enrollment.
        Enrollment.objects.get_or_create(user=request.user, course=course)
        return Response(
            PaymentSerializer(payment, context={"request": request}).data,
            status=status.HTTP_201_CREATED,
        )

    @action(
        detail=True,
        methods=["get", "post"],
        permission_classes=[permissions.IsAuthenticated],
    )
    def progress(self, request, slug=None):
        """GET/POST /courses/{slug}/progress/ — read or mark a lesson complete.

        POST body: {"lesson_id": <int>} appends to completed_lessons and
        recomputes the percentage. Locked lessons cannot be completed.
        """
        course = self.get_object()
        try:
            enrollment = Enrollment.objects.get(user=request.user, course=course)
        except Enrollment.DoesNotExist:
            return Response(
                {"detail": "Not enrolled in this course."},
                status=status.HTTP_404_NOT_FOUND,
            )

        if request.method == "POST":
            # Coerce to int so stored ids stay consistent regardless of whether
            # the request was JSON (int) or form-encoded (str).
            try:
                lesson_id = int(request.data.get("lesson_id"))
            except (TypeError, ValueError):
                return Response(
                    {"detail": "A numeric lesson_id is required."},
                    status=status.HTTP_400_BAD_REQUEST,
                )
            try:
                lesson = Lesson.objects.get(id=lesson_id, course=course)
            except Lesson.DoesNotExist:
                return Response(
                    {"detail": "Lesson not found in this course."},
                    status=status.HTTP_400_BAD_REQUEST,
                )
            # Honour the paywall: only preview or unlocked lessons count.
            if not lesson.is_preview and not user_has_course_access(
                request.user, course
            ):
                return Response(
                    {"detail": "Bu dars qulflangan. Avval kursni xarid qiling."},
                    status=status.HTTP_402_PAYMENT_REQUIRED,
                )
            if lesson_id not in enrollment.completed_lessons:
                enrollment.completed_lessons.append(lesson_id)
                enrollment.recalculate_progress()

        serializer = EnrollmentSerializer(enrollment, context={"request": request})
        return Response(serializer.data)

    @action(
        detail=True,
        methods=["post"],
        permission_classes=[permissions.IsAuthenticated],
    )
    def review(self, request, slug=None):
        """POST /courses/{slug}/review/ — create or update the user's review."""
        course = self.get_object()
        review, _ = Review.objects.update_or_create(
            user=request.user,
            course=course,
            defaults={
                "rating": request.data.get("rating", 5),
                "comment": request.data.get("comment", ""),
            },
        )
        return Response(
            ReviewSerializer(review).data, status=status.HTTP_201_CREATED
        )


@extend_schema(tags=["enrollments"])
class EnrollmentViewSet(viewsets.ReadOnlyModelViewSet):
    """The authenticated user's own enrollments (Continue Watching, etc.)."""

    serializer_class = EnrollmentSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return (
            Enrollment.objects.filter(user=self.request.user)
            .select_related("course", "course__category", "course__instructor")
            .prefetch_related("course__lessons", "course__reviews")
        )


@extend_schema(tags=["certificates"])
class CertificateViewSet(viewsets.ReadOnlyModelViewSet):
    """The authenticated user's certificates, plus public lookup by number."""

    serializer_class = CertificateSerializer
    lookup_field = "certificate_number"

    def get_permissions(self):
        # Verification by certificate number is public; the list is private.
        if self.action == "retrieve":
            return [permissions.AllowAny()]
        return [permissions.IsAuthenticated()]

    def get_queryset(self):
        base = Certificate.objects.select_related(
            "course", "course__category", "course__instructor", "user"
        )
        if self.action == "retrieve":
            return base
        return base.filter(user=self.request.user)


@extend_schema(tags=["payments"])
class PaymentViewSet(viewsets.ReadOnlyModelViewSet):
    """The authenticated user's payment history."""

    serializer_class = PaymentSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Payment.objects.filter(user=self.request.user).select_related(
            "course", "course__category"
        )
