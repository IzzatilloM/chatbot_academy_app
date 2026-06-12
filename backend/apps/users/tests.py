"""Unit + API tests for the users/auth module."""
from django.contrib.auth import get_user_model
from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase

User = get_user_model()


class UserModelTests(APITestCase):
    def test_create_user_hashes_password(self):
        user = User.objects.create_user(
            email="a@b.com", username="ab", password="StrongPass123"
        )
        self.assertNotEqual(user.password, "StrongPass123")
        self.assertTrue(user.check_password("StrongPass123"))

    def test_email_is_required(self):
        with self.assertRaises(ValueError):
            User.objects.create_user(email="", username="x", password="x")

    def test_streak_starts_at_one_on_first_touch(self):
        user = User.objects.create_user(
            email="c@d.com", username="cd", password="StrongPass123"
        )
        user.touch_streak()
        self.assertEqual(user.streak_days, 1)
        self.assertIsNotNone(user.last_active)


class AuthFlowTests(APITestCase):
    def setUp(self):
        self.register_url = reverse("v1:users:register")
        self.login_url = reverse("v1:users:login")
        self.me_url = reverse("v1:users:me")

    def test_register_creates_account(self):
        payload = {
            "email": "new@user.com",
            "username": "newuser",
            "full_name": "New User",
            "password": "StrongPass123",
            "password_confirm": "StrongPass123",
        }
        res = self.client.post(self.register_url, payload)
        self.assertEqual(res.status_code, status.HTTP_201_CREATED)
        self.assertTrue(User.objects.filter(email="new@user.com").exists())
        self.assertNotIn("password", res.data)

    def test_register_rejects_mismatched_passwords(self):
        payload = {
            "email": "x@user.com",
            "username": "xu",
            "password": "StrongPass123",
            "password_confirm": "Different123",
        }
        res = self.client.post(self.register_url, payload)
        self.assertEqual(res.status_code, status.HTTP_400_BAD_REQUEST)

    def test_login_returns_tokens_and_user(self):
        User.objects.create_user(
            email="login@user.com", username="loginuser", password="StrongPass123"
        )
        res = self.client.post(
            self.login_url, {"email": "login@user.com", "password": "StrongPass123"}
        )
        self.assertEqual(res.status_code, status.HTTP_200_OK)
        self.assertIn("access", res.data)
        self.assertIn("refresh", res.data)
        self.assertEqual(res.data["user"]["email"], "login@user.com")

    def test_me_requires_authentication(self):
        res = self.client.get(self.me_url)
        self.assertEqual(res.status_code, status.HTTP_401_UNAUTHORIZED)

    def test_me_returns_profile_when_authenticated(self):
        user = User.objects.create_user(
            email="me@user.com", username="meuser", password="StrongPass123"
        )
        self.client.force_authenticate(user=user)
        res = self.client.get(self.me_url)
        self.assertEqual(res.status_code, status.HTTP_200_OK)
        self.assertEqual(res.data["email"], "me@user.com")
