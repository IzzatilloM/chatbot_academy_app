"""Domain models for the three thesis innovations.

1. AI-tutor          -> TutorThread / TutorMessage  (adaptive Uzbek tutor)
2. Bot-evaluates-bot -> BotProject  + EvaluationReport
3. No-code -> code   -> ProjectTemplate (same bot as visual blocks AND Python)

A "bot" is defined entirely by data (a list of *intents*) so it can be built
in the no-code editor, run by the deterministic runtime, scored by the
evaluator and printed as Python — all from one source of truth.
"""
from django.conf import settings
from django.db import models
from django.utils.text import slugify
from django.utils.translation import gettext_lazy as _


class Difficulty(models.TextChoices):
    BEGINNER = "beginner", _("Beginner")
    INTERMEDIATE = "intermediate", _("Intermediate")
    ADVANCED = "advanced", _("Advanced")


# ── 3) No-code → code bridge ────────────────────────────────────────────────
class ProjectTemplate(models.Model):
    """A reference chatbot project shown in two synchronised representations.

    ``nocode_blocks`` is the visual (drag-and-drop style) version and
    ``python_code`` is the equivalent real implementation — this is the
    "no-code → kod ko'prigi". ``starter_intents`` seed the learner's editable
    copy; ``test_cases`` are what the evaluator runs against the finished bot.
    """

    title = models.CharField(max_length=160)
    slug = models.SlugField(max_length=180, unique=True, blank=True)
    summary = models.CharField(max_length=240, blank=True)
    description = models.TextField(blank=True)
    # Mahalliy (O'zbekiston) kontekst — nega bu loyiha foydali.
    local_context = models.TextField(blank=True)

    difficulty = models.CharField(
        max_length=20, choices=Difficulty.choices, default=Difficulty.BEGINNER
    )
    platform = models.CharField(max_length=40, default="Telegram")
    icon = models.CharField(max_length=40, blank=True)
    color = models.CharField(max_length=9, default="#6C63FF")

    # The bot, as data. Each intent: {name, display, patterns[], responses[], required}
    starter_intents = models.JSONField(default=list, blank=True)
    fallback_response = models.TextField(
        default="Kechirasiz, tushunmadim. Boshqacha so'rab ko'ring."
    )

    # Two faces of the same bot.
    nocode_blocks = models.JSONField(default=list, blank=True)
    python_code = models.TextField(blank=True)

    # Evaluator test suite: [{input, expect_intent|null, must_include[]}]
    test_cases = models.JSONField(default=list, blank=True)

    order = models.PositiveSmallIntegerField(default=0)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["order", "title"]

    def __str__(self):
        return self.title

    def save(self, *args, **kwargs):
        if not self.slug:
            self.slug = slugify(self.title)[:180]
        super().save(*args, **kwargs)

    @property
    def required_intent_names(self):
        return [i["name"] for i in self.starter_intents if i.get("required")]


# ── 2) Chatbot that learners build ──────────────────────────────────────────
class BotProject(models.Model):
    """A chatbot a learner is building, owned by one user.

    The bot is just ``intents`` + ``fallback_response`` — the same shape the
    runtime, evaluator and code generator all consume.
    """

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="bot_projects"
    )
    template = models.ForeignKey(
        ProjectTemplate,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="projects",
    )
    name = models.CharField(max_length=160)
    description = models.TextField(blank=True)

    intents = models.JSONField(default=list, blank=True)
    fallback_response = models.TextField(
        default="Kechirasiz, tushunmadim. Boshqacha so'rab ko'ring."
    )

    # Cache of the most recent evaluation so lists render without re-running.
    last_score = models.PositiveSmallIntegerField(null=True, blank=True)
    last_evaluated_at = models.DateTimeField(null=True, blank=True)

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-updated_at"]

    def __str__(self):
        return f"{self.name} · {self.user}"

    def as_bot(self):
        """The runtime/evaluator/codegen contract for this project."""
        return {"intents": self.intents, "fallback_response": self.fallback_response}


class EvaluationReport(models.Model):
    """One run of the evaluator chatbot against a BotProject.

    Reproducible: the same bot + same test suite always yields the same score,
    which is what makes "chatbot baholaydi" defensible in a thesis.
    """

    project = models.ForeignKey(
        BotProject, on_delete=models.CASCADE, related_name="reports"
    )
    score = models.PositiveSmallIntegerField(default=0)  # 0..100
    grade = models.CharField(max_length=2, default="F")
    passed_cases = models.PositiveSmallIntegerField(default=0)
    total_cases = models.PositiveSmallIntegerField(default=0)
    breakdown = models.JSONField(default=list, blank=True)  # rubric line items
    transcript = models.JSONField(default=list, blank=True)  # per test-case log
    feedback = models.TextField(blank=True)
    used_llm = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return f"{self.project.name}: {self.score}/100 ({self.grade})"


# ── 1) Adaptive AI-tutor ────────────────────────────────────────────────────
class TutorThread(models.Model):
    """A tutoring conversation. ``level`` adapts over time and steers depth."""

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="tutor_threads"
    )
    title = models.CharField(max_length=160, default="AI-tyutor bilan suhbat")
    level = models.CharField(
        max_length=20, choices=Difficulty.choices, default=Difficulty.BEGINNER
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-updated_at"]

    def __str__(self):
        return f"{self.title} · {self.user} ({self.level})"


class TutorMessage(models.Model):
    ROLE_CHOICES = [("user", "user"), ("assistant", "assistant")]

    thread = models.ForeignKey(
        TutorThread, on_delete=models.CASCADE, related_name="messages"
    )
    role = models.CharField(max_length=10, choices=ROLE_CHOICES)
    content = models.TextField()
    meta = models.JSONField(default=dict, blank=True)  # suggestions, level, source
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["created_at"]

    def __str__(self):
        return f"[{self.role}] {self.content[:40]}"
