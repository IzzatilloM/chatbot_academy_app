from django.contrib import admin

from .models import (
    BotProject,
    EvaluationReport,
    ProjectTemplate,
    TutorMessage,
    TutorThread,
)


@admin.register(ProjectTemplate)
class ProjectTemplateAdmin(admin.ModelAdmin):
    list_display = ("title", "slug", "difficulty", "platform", "order")
    list_filter = ("difficulty", "platform")
    prepopulated_fields = {"slug": ("title",)}


@admin.register(BotProject)
class BotProjectAdmin(admin.ModelAdmin):
    list_display = ("name", "user", "template", "last_score", "updated_at")
    list_filter = ("template",)
    search_fields = ("name", "user__email")


@admin.register(EvaluationReport)
class EvaluationReportAdmin(admin.ModelAdmin):
    list_display = ("project", "score", "grade", "passed_cases", "total_cases", "created_at")
    list_filter = ("grade", "used_llm")


class TutorMessageInline(admin.TabularInline):
    model = TutorMessage
    extra = 0
    readonly_fields = ("role", "content", "created_at")


@admin.register(TutorThread)
class TutorThreadAdmin(admin.ModelAdmin):
    list_display = ("title", "user", "level", "updated_at")
    list_filter = ("level",)
    inlines = [TutorMessageInline]
