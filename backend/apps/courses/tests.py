"""API tests for the course catalogue and enrollment flow."""
from django.contrib.auth import get_user_model
from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase

from .models import Category, Certificate, Course, Lesson, Payment

User = get_user_model()


class CourseCatalogueTests(APITestCase):
    def setUp(self):
        self.category = Category.objects.create(name="Telegram Bots")
        self.course = Course.objects.create(
            title="Build a Telegram Bot", category=self.category, is_free=True
        )
        Lesson.objects.create(
            course=self.course, title="Intro", youtube_video_id="abc123", order=1
        )
        Lesson.objects.create(
            course=self.course, title="Handlers", youtube_video_id="def456", order=2
        )

    def test_course_list_is_public(self):
        res = self.client.get(reverse("v1:courses:course-list"))
        self.assertEqual(res.status_code, status.HTTP_200_OK)
        self.assertEqual(res.data["count"], 1)

    def test_course_detail_includes_lessons(self):
        url = reverse("v1:courses:course-detail", args=[self.course.slug])
        res = self.client.get(url)
        self.assertEqual(res.status_code, status.HTTP_200_OK)
        self.assertEqual(len(res.data["lessons"]), 2)
        self.assertEqual(res.data["is_enrolled"], False)


class EnrollmentFlowTests(APITestCase):
    def setUp(self):
        self.user = User.objects.create_user(
            email="s@s.com", username="student", password="StrongPass123"
        )
        self.category = Category.objects.create(name="Python")
        self.course = Course.objects.create(title="Python Basics", category=self.category)
        self.lesson = Lesson.objects.create(
            course=self.course, title="Variables", youtube_video_id="vid1", order=1
        )
        self.client.force_authenticate(user=self.user)

    def test_enroll_is_idempotent(self):
        url = reverse("v1:courses:course-enroll", args=[self.course.slug])
        first = self.client.post(url)
        second = self.client.post(url)
        self.assertEqual(first.status_code, status.HTTP_201_CREATED)
        self.assertEqual(second.status_code, status.HTTP_200_OK)
        self.assertEqual(self.user.enrollments.count(), 1)

    def test_progress_marks_lesson_complete(self):
        self.client.post(reverse("v1:courses:course-enroll", args=[self.course.slug]))
        url = reverse("v1:courses:course-progress", args=[self.course.slug])
        res = self.client.post(url, {"lesson_id": self.lesson.id})
        self.assertEqual(res.status_code, status.HTTP_200_OK)
        self.assertEqual(res.data["progress_percentage"], 100)
        self.assertIn(self.lesson.id, res.data["completed_lessons"])

    def test_enroll_requires_auth(self):
        self.client.force_authenticate(user=None)
        url = reverse("v1:courses:course-enroll", args=[self.course.slug])
        res = self.client.post(url)
        self.assertEqual(res.status_code, status.HTTP_401_UNAUTHORIZED)

    def test_completing_course_issues_certificate(self):
        self.client.post(reverse("v1:courses:course-enroll", args=[self.course.slug]))
        self.client.post(
            reverse("v1:courses:course-progress", args=[self.course.slug]),
            {"lesson_id": self.lesson.id},
        )
        self.assertTrue(
            Certificate.objects.filter(user=self.user, course=self.course).exists()
        )
        res = self.client.get(reverse("v1:courses:certificate-list"))
        self.assertEqual(res.status_code, status.HTTP_200_OK)
        self.assertEqual(res.data["count"], 1)


class PaywallTests(APITestCase):
    def setUp(self):
        self.user = User.objects.create_user(
            email="p@p.com", username="payer", password="StrongPass123"
        )
        self.category = Category.objects.create(name="AI")
        self.course = Course.objects.create(
            title="Paid GPT Course",
            category=self.category,
            is_free=False,
            price=149000,
        )
        self.preview = Lesson.objects.create(
            course=self.course,
            title="Free preview",
            youtube_video_id="prev1",
            order=1,
            is_preview=True,
        )
        self.locked = Lesson.objects.create(
            course=self.course,
            title="Paid lesson",
            youtube_video_id="lock1",
            order=2,
            is_preview=False,
        )
        self.client.force_authenticate(user=self.user)

    def test_locked_lesson_hides_video_id(self):
        url = reverse("v1:courses:course-detail", args=[self.course.slug])
        lessons = {l["title"]: l for l in self.client.get(url).data["lessons"]}
        self.assertEqual(lessons["Free preview"]["youtube_video_id"], "prev1")
        self.assertTrue(lessons["Paid lesson"]["is_locked"])
        self.assertEqual(lessons["Paid lesson"]["youtube_video_id"], "")

    def test_enroll_blocked_until_paid(self):
        url = reverse("v1:courses:course-enroll", args=[self.course.slug])
        res = self.client.post(url)
        self.assertEqual(res.status_code, status.HTTP_402_PAYMENT_REQUIRED)
        self.assertTrue(res.data["requires_payment"])

    def test_checkout_unlocks_course(self):
        checkout = reverse("v1:courses:course-checkout", args=[self.course.slug])
        res = self.client.post(checkout, {"method": "click"})
        self.assertEqual(res.status_code, status.HTTP_201_CREATED)
        self.assertTrue(
            Payment.objects.filter(
                user=self.user, course=self.course, status="completed"
            ).exists()
        )
        # The locked lesson is now playable.
        detail = reverse("v1:courses:course-detail", args=[self.course.slug])
        lessons = {l["title"]: l for l in self.client.get(detail).data["lessons"]}
        self.assertFalse(lessons["Paid lesson"]["is_locked"])
        self.assertEqual(lessons["Paid lesson"]["youtube_video_id"], "lock1")
