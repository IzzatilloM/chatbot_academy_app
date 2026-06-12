"""Serializers for tutor, bot projects, evaluation and templates."""
from rest_framework import serializers

from .models import (
    BotProject,
    EvaluationReport,
    ProjectTemplate,
    TutorMessage,
    TutorThread,
)


class ProjectTemplateListSerializer(serializers.ModelSerializer):
    class Meta:
        model = ProjectTemplate
        fields = (
            "id", "title", "slug", "summary", "difficulty",
            "platform", "icon", "color", "order",
        )


class ProjectTemplateDetailSerializer(serializers.ModelSerializer):
    class Meta:
        model = ProjectTemplate
        fields = (
            "id", "title", "slug", "summary", "description", "local_context",
            "difficulty", "platform", "icon", "color",
            "starter_intents", "fallback_response",
            "nocode_blocks", "python_code", "test_cases", "order",
        )


class EvaluationReportSerializer(serializers.ModelSerializer):
    class Meta:
        model = EvaluationReport
        fields = (
            "id", "score", "grade", "passed_cases", "total_cases",
            "breakdown", "transcript", "feedback", "used_llm", "created_at",
        )
        read_only_fields = fields


class BotProjectSerializer(serializers.ModelSerializer):
    template_title = serializers.CharField(source="template.title", read_only=True, default="")
    template_slug = serializers.CharField(source="template.slug", read_only=True, default="")
    intents_count = serializers.SerializerMethodField()

    class Meta:
        model = BotProject
        fields = (
            "id", "name", "description", "template", "template_title", "template_slug",
            "intents", "fallback_response", "intents_count",
            "last_score", "last_evaluated_at", "created_at", "updated_at",
        )
        read_only_fields = ("id", "last_score", "last_evaluated_at", "created_at", "updated_at")

    def get_intents_count(self, obj):
        return len(obj.intents or [])


class TutorMessageSerializer(serializers.ModelSerializer):
    class Meta:
        model = TutorMessage
        fields = ("id", "role", "content", "meta", "created_at")
        read_only_fields = fields


class TutorThreadSerializer(serializers.ModelSerializer):
    messages = TutorMessageSerializer(many=True, read_only=True)

    class Meta:
        model = TutorThread
        fields = ("id", "title", "level", "messages", "created_at", "updated_at")
        read_only_fields = ("id", "messages", "created_at", "updated_at")
