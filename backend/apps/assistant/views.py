"""API for the three innovations.

Tutor:      POST /assistant/tutor/threads/{id}/message/   adaptive reply
Builder:    CRUD /assistant/projects/  + /chat/ (run your bot live)
Evaluator:  POST /assistant/projects/{id}/evaluate/        grade the bot
Bridge:     GET  /assistant/projects/{id}/code/            export to Python
Templates:  GET  /assistant/templates/  (no-code blocks + Python side by side)
"""
from django.utils import timezone
from drf_spectacular.utils import extend_schema
from rest_framework import permissions, status, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response

from . import bot_runtime, codegen, evaluator, tutor
from .models import (
    BotProject,
    EvaluationReport,
    ProjectTemplate,
    TutorMessage,
    TutorThread,
)
from .serializers import (
    BotProjectSerializer,
    EvaluationReportSerializer,
    ProjectTemplateDetailSerializer,
    ProjectTemplateListSerializer,
    TutorMessageSerializer,
    TutorThreadSerializer,
)


@extend_schema(tags=["templates"])
class ProjectTemplateViewSet(viewsets.ReadOnlyModelViewSet):
    """Reference projects — the no-code blocks and Python side by side."""

    queryset = ProjectTemplate.objects.all()
    permission_classes = [permissions.AllowAny]
    lookup_field = "slug"

    def get_serializer_class(self):
        if self.action == "retrieve":
            return ProjectTemplateDetailSerializer
        return ProjectTemplateListSerializer


@extend_schema(tags=["tutor"])
class TutorThreadViewSet(viewsets.ModelViewSet):
    """Adaptive AI-tutor conversations owned by the current user."""

    serializer_class = TutorThreadSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return TutorThread.objects.filter(user=self.request.user).prefetch_related(
            "messages"
        )

    def perform_create(self, serializer):
        # New threads start at a level inferred from the learner's XP.
        xp = getattr(self.request.user, "xp", 0)
        level = "advanced" if xp >= 3000 else "intermediate" if xp >= 1000 else "beginner"
        thread = serializer.save(user=self.request.user, level=level)
        TutorMessage.objects.create(
            thread=thread, role="assistant", content=tutor.WELCOME,
            meta={"suggestions": tutor._suggestions(level), "source": "kb"},
        )

    @action(detail=True, methods=["post"])
    def message(self, request, pk=None):
        """POST {content} → store learner turn, adapt level, reply."""
        thread = self.get_object()
        content = (request.data.get("content") or "").strip()
        if not content:
            return Response(
                {"detail": "Bo'sh xabar yuborib bo'lmaydi."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        TutorMessage.objects.create(thread=thread, role="user", content=content)

        history = [
            {"role": m.role, "content": m.content}
            for m in thread.messages.order_by("created_at")
        ]
        result = tutor.answer(content, thread.level, history)

        thread.level = result["level"]
        thread.save(update_fields=["level", "updated_at"])

        reply = TutorMessage.objects.create(
            thread=thread,
            role="assistant",
            content=result["reply"],
            meta={
                "suggestions": result["suggestions"],
                "level": result["level"],
                "source": result["source"],
            },
        )
        return Response(
            {
                "message": TutorMessageSerializer(reply).data,
                "level": result["level"],
            },
            status=status.HTTP_201_CREATED,
        )


@extend_schema(tags=["bot-projects"])
class BotProjectViewSet(viewsets.ModelViewSet):
    """The learner's chatbots: build, test live, evaluate, export to code."""

    serializer_class = BotProjectSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return BotProject.objects.filter(user=self.request.user).select_related(
            "template"
        )

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)

    @action(detail=False, methods=["post"], url_path="from-template")
    def from_template(self, request):
        """POST {template} → clone a template's starter intents into a project."""
        slug = request.data.get("template")
        template = ProjectTemplate.objects.filter(slug=slug).first()
        if not template:
            return Response(
                {"detail": "Andoza topilmadi."}, status=status.HTTP_404_NOT_FOUND
            )
        project = BotProject.objects.create(
            user=request.user,
            template=template,
            name=request.data.get("name") or template.title,
            description=template.summary,
            intents=template.starter_intents,
            fallback_response=template.fallback_response,
        )
        return Response(
            BotProjectSerializer(project).data, status=status.HTTP_201_CREATED
        )

    @action(detail=True, methods=["post"])
    def chat(self, request, pk=None):
        """POST {message} → run the learner's own bot once and return its reply."""
        project = self.get_object()
        message = (request.data.get("message") or "").strip()
        if not message:
            return Response(
                {"detail": "Xabar bo'sh."}, status=status.HTTP_400_BAD_REQUEST
            )
        result = bot_runtime.respond(message, project.as_bot())
        return Response(result)

    @action(detail=True, methods=["post"])
    def evaluate(self, request, pk=None):
        """POST → the evaluator chatbot tests this bot and stores a report."""
        project = self.get_object()
        if project.template:
            test_cases = project.template.test_cases
            required = project.template.required_intent_names
        else:
            test_cases, required = [], []

        report_data = evaluator.evaluate(
            project.as_bot(), test_cases, required, use_llm=True
        )
        report = EvaluationReport.objects.create(project=project, **report_data)

        project.last_score = report.score
        project.last_evaluated_at = timezone.now()
        project.save(update_fields=["last_score", "last_evaluated_at"])

        return Response(
            EvaluationReportSerializer(report).data, status=status.HTTP_201_CREATED
        )

    @action(detail=True, methods=["get"])
    def reports(self, request, pk=None):
        project = self.get_object()
        return Response(
            EvaluationReportSerializer(project.reports.all(), many=True).data
        )

    @action(detail=True, methods=["get"])
    def code(self, request, pk=None):
        """GET → the learner's bot exported as real Python (no-code → kod)."""
        project = self.get_object()
        return Response(
            {
                "language": "python",
                "filename": "bot.py",
                "code": codegen.to_python(project.as_bot(), name=project.name),
            }
        )
