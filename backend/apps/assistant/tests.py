"""Tests for the assistant app: runtime, evaluator, tutor, codegen and API."""
from django.contrib.auth import get_user_model
from rest_framework.test import APITestCase

from . import bot_runtime, codegen, evaluator, tutor
from .models import BotProject, ProjectTemplate

User = get_user_model()

BOT = {
    "intents": [
        {"name": "salom", "patterns": ["salom", "assalomu alaykum"],
         "responses": ["Assalomu alaykum!"], "required": True},
        {"name": "narx", "patterns": ["narx", "qancha turadi", "narxi qancha"],
         "responses": ["Narxi 50 000 so'm."], "required": True},
    ],
    "fallback_response": "Tushunmadim.",
}


class RuntimeTests(APITestCase):
    def test_matches_intent(self):
        result = bot_runtime.respond("assalomu alaykum", BOT)
        self.assertTrue(result["matched"])
        self.assertEqual(result["intent"], "salom")

    def test_matches_by_keyword_overlap(self):
        result = bot_runtime.respond("bu mahsulot narxi qancha", BOT)
        self.assertEqual(result["intent"], "narx")

    def test_falls_back(self):
        result = bot_runtime.respond("ob-havo qanday", BOT)
        self.assertFalse(result["matched"])
        self.assertEqual(result["reply"], "Tushunmadim.")

    def test_reply_is_deterministic(self):
        a = bot_runtime.respond("salom", BOT)
        b = bot_runtime.respond("salom", BOT)
        self.assertEqual(a["reply"], b["reply"])


class EvaluatorTests(APITestCase):
    TESTS = [
        {"input": "salom", "expect_intent": "salom", "must_include": []},
        {"input": "narxi qancha", "expect_intent": "narx", "must_include": ["50 000"]},
        {"input": "begona savol", "expect_intent": None, "must_include": []},
    ]

    def test_good_bot_scores_high(self):
        report = evaluator.evaluate(BOT, self.TESTS, ["salom", "narx"], use_llm=False)
        self.assertGreaterEqual(report["score"], 80)
        self.assertEqual(report["grade"], "B" if report["score"] < 90 else "A")

    def test_reproducible(self):
        r1 = evaluator.evaluate(BOT, self.TESTS, ["salom", "narx"], use_llm=False)
        r2 = evaluator.evaluate(BOT, self.TESTS, ["salom", "narx"], use_llm=False)
        self.assertEqual(r1["score"], r2["score"])

    def test_empty_bot_scores_low(self):
        empty = {"intents": [], "fallback_response": "?"}
        report = evaluator.evaluate(empty, self.TESTS, ["salom", "narx"], use_llm=False)
        self.assertLess(report["score"], 50)


class TutorTests(APITestCase):
    def test_kb_answer(self):
        result = tutor.answer("intent nima?", "beginner")
        self.assertIn("Intent", result["reply"])
        self.assertEqual(result["source"], "kb")

    def test_level_lowers_on_confusion(self):
        self.assertEqual(tutor.adjust_level("intermediate", "tushunmadim"), "beginner")

    def test_level_raises_on_advanced_terms(self):
        self.assertEqual(tutor.adjust_level("beginner", "webhook qanday ishlaydi"), "intermediate")


class CodegenTests(APITestCase):
    def test_generates_compilable_python(self):
        code = codegen.to_python(BOT, name="Test bot")
        compile(code, "bot.py", "exec")  # raises SyntaxError if invalid
        self.assertIn("INTENTS", code)


class AssistantAPITests(APITestCase):
    def setUp(self):
        self.user = User.objects.create_user(
            email="t@t.uz", username="t", password="pass12345"
        )
        self.client.force_authenticate(self.user)
        self.template = ProjectTemplate.objects.create(
            title="Demo", slug="demo",
            starter_intents=BOT["intents"],
            fallback_response=BOT["fallback_response"],
            test_cases=EvaluatorTests.TESTS,
        )

    def test_tutor_thread_flow(self):
        thread = self.client.post("/api/v1/assistant/tutor/threads/", {}, format="json")
        self.assertEqual(thread.status_code, 201)
        tid = thread.data["id"]
        # Welcome message auto-created.
        self.assertEqual(len(thread.data["messages"]), 1)
        reply = self.client.post(
            f"/api/v1/assistant/tutor/threads/{tid}/message/",
            {"content": "intent nima?"}, format="json",
        )
        self.assertEqual(reply.status_code, 201)
        self.assertTrue(reply.data["message"]["content"])

    def test_project_from_template_chat_evaluate_code(self):
        created = self.client.post(
            "/api/v1/assistant/projects/from-template/",
            {"template": "demo"}, format="json",
        )
        self.assertEqual(created.status_code, 201)
        pid = created.data["id"]

        chat = self.client.post(
            f"/api/v1/assistant/projects/{pid}/chat/",
            {"message": "salom"}, format="json",
        )
        self.assertTrue(chat.data["matched"])

        report = self.client.post(f"/api/v1/assistant/projects/{pid}/evaluate/")
        self.assertEqual(report.status_code, 201)
        self.assertGreaterEqual(report.data["score"], 80)

        code = self.client.get(f"/api/v1/assistant/projects/{pid}/code/")
        self.assertEqual(code.data["language"], "python")
        self.assertIn("INTENTS", code.data["code"])

        # last_score cached on the project.
        proj = BotProject.objects.get(id=pid)
        self.assertIsNotNone(proj.last_score)
