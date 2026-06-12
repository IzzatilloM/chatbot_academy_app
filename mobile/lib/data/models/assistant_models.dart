import 'package:equatable/equatable.dart';

/// Data models for the three innovations. They mirror the backend
/// `apps.assistant` serializers. A bot is just intents + a fallback, so the
/// same [BotIntent] list feeds the no-code editor, the live runtime, the
/// evaluator and the Python exporter.

// ── Intent (the unit of a no-code bot) ──────────────────────────────────────
class BotIntent extends Equatable {
  const BotIntent({
    required this.name,
    this.display = '',
    this.patterns = const [],
    this.responses = const [],
    this.required = false,
  });

  final String name;
  final String display;
  final List<String> patterns;
  final List<String> responses;
  final bool required;

  String get label => display.isNotEmpty ? display : name;

  factory BotIntent.fromJson(Map<String, dynamic> j) => BotIntent(
        name: j['name'] as String? ?? '',
        display: j['display'] as String? ?? '',
        patterns: (j['patterns'] as List? ?? []).map((e) => '$e').toList(),
        responses: (j['responses'] as List? ?? []).map((e) => '$e').toList(),
        required: j['required'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'display': display,
        'patterns': patterns,
        'responses': responses,
        'required': required,
      };

  BotIntent copyWith({
    String? name,
    String? display,
    List<String>? patterns,
    List<String>? responses,
    bool? required,
  }) =>
      BotIntent(
        name: name ?? this.name,
        display: display ?? this.display,
        patterns: patterns ?? this.patterns,
        responses: responses ?? this.responses,
        required: required ?? this.required,
      );

  @override
  List<Object?> get props => [name, display, patterns, responses, required];
}

// ── Project template (no-code ↔ code source of truth) ───────────────────────
class TestCase extends Equatable {
  const TestCase({required this.input, this.expectIntent, this.mustInclude = const []});

  final String input;
  final String? expectIntent; // null => should fall back
  final List<String> mustInclude;

  factory TestCase.fromJson(Map<String, dynamic> j) => TestCase(
        input: j['input'] as String? ?? '',
        expectIntent: j['expect_intent'] as String?,
        mustInclude: (j['must_include'] as List? ?? []).map((e) => '$e').toList(),
      );

  @override
  List<Object?> get props => [input, expectIntent, mustInclude];
}

class ProjectTemplate extends Equatable {
  const ProjectTemplate({
    required this.id,
    required this.title,
    required this.slug,
    this.summary = '',
    this.description = '',
    this.localContext = '',
    this.difficulty = 'beginner',
    this.platform = 'Telegram',
    this.icon = '',
    this.color = '#6C63FF',
    this.starterIntents = const [],
    this.fallbackResponse = '',
    this.pythonCode = '',
    this.testCases = const [],
  });

  final int id;
  final String title;
  final String slug;
  final String summary;
  final String description;
  final String localContext;
  final String difficulty;
  final String platform;
  final String icon;
  final String color;
  final List<BotIntent> starterIntents;
  final String fallbackResponse;
  final String pythonCode;
  final List<TestCase> testCases;

  factory ProjectTemplate.fromJson(Map<String, dynamic> j) => ProjectTemplate(
        id: j['id'] as int,
        title: j['title'] as String? ?? '',
        slug: j['slug'] as String? ?? '',
        summary: j['summary'] as String? ?? '',
        description: j['description'] as String? ?? '',
        localContext: j['local_context'] as String? ?? '',
        difficulty: j['difficulty'] as String? ?? 'beginner',
        platform: j['platform'] as String? ?? 'Telegram',
        icon: j['icon'] as String? ?? '',
        color: j['color'] as String? ?? '#6C63FF',
        starterIntents: (j['starter_intents'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(BotIntent.fromJson)
            .toList(),
        fallbackResponse: j['fallback_response'] as String? ?? '',
        pythonCode: j['python_code'] as String? ?? '',
        testCases: (j['test_cases'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(TestCase.fromJson)
            .toList(),
      );

  @override
  List<Object?> get props => [id, slug];
}

// ── Learner's bot project ───────────────────────────────────────────────────
class BotProject extends Equatable {
  const BotProject({
    required this.id,
    required this.name,
    this.description = '',
    this.templateSlug = '',
    this.intents = const [],
    this.fallbackResponse = '',
    this.intentsCount = 0,
    this.lastScore,
  });

  final int id;
  final String name;
  final String description;
  final String templateSlug;
  final List<BotIntent> intents;
  final String fallbackResponse;
  final int intentsCount;
  final int? lastScore;

  factory BotProject.fromJson(Map<String, dynamic> j) => BotProject(
        id: j['id'] as int,
        name: j['name'] as String? ?? '',
        description: j['description'] as String? ?? '',
        templateSlug: j['template_slug'] as String? ?? '',
        intents: (j['intents'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(BotIntent.fromJson)
            .toList(),
        fallbackResponse: j['fallback_response'] as String? ?? '',
        intentsCount: j['intents_count'] as int? ?? 0,
        lastScore: j['last_score'] as int?,
      );

  @override
  List<Object?> get props => [id, name, intents, lastScore];
}

// ── Live runtime reply (chat with your own bot) ─────────────────────────────
class BotReply extends Equatable {
  const BotReply({required this.reply, this.intent, this.confidence = 0, this.matched = false});

  final String reply;
  final String? intent;
  final double confidence;
  final bool matched;

  factory BotReply.fromJson(Map<String, dynamic> j) => BotReply(
        reply: j['reply'] as String? ?? '',
        intent: j['intent'] as String?,
        confidence: (j['confidence'] as num? ?? 0).toDouble(),
        matched: j['matched'] as bool? ?? false,
      );

  @override
  List<Object?> get props => [reply, intent, matched];
}

// ── Evaluation report (chatbot baholaydi) ───────────────────────────────────
class RubricLine extends Equatable {
  const RubricLine({required this.name, required this.earned, required this.max, this.detail = ''});

  final String name;
  final double earned;
  final int max;
  final String detail;

  factory RubricLine.fromJson(Map<String, dynamic> j) => RubricLine(
        name: j['name'] as String? ?? '',
        earned: (j['earned'] as num? ?? 0).toDouble(),
        max: j['max'] as int? ?? 0,
        detail: j['detail'] as String? ?? '',
      );

  @override
  List<Object?> get props => [name, earned, max];
}

class TranscriptItem extends Equatable {
  const TranscriptItem({
    required this.input,
    this.expectedIntent,
    this.matchedIntent,
    this.reply = '',
    this.ok = false,
    this.missingKeywords = const [],
  });

  final String input;
  final String? expectedIntent;
  final String? matchedIntent;
  final String reply;
  final bool ok;
  final List<String> missingKeywords;

  factory TranscriptItem.fromJson(Map<String, dynamic> j) => TranscriptItem(
        input: j['input'] as String? ?? '',
        expectedIntent: j['expected_intent'] as String?,
        matchedIntent: j['matched_intent'] as String?,
        reply: j['reply'] as String? ?? '',
        ok: j['ok'] as bool? ?? false,
        missingKeywords:
            (j['missing_keywords'] as List? ?? []).map((e) => '$e').toList(),
      );

  @override
  List<Object?> get props => [input, ok];
}

class EvaluationReport extends Equatable {
  const EvaluationReport({
    required this.id,
    required this.score,
    required this.grade,
    this.passedCases = 0,
    this.totalCases = 0,
    this.breakdown = const [],
    this.transcript = const [],
    this.feedback = '',
    this.usedLlm = false,
  });

  final int id;
  final int score;
  final String grade;
  final int passedCases;
  final int totalCases;
  final List<RubricLine> breakdown;
  final List<TranscriptItem> transcript;
  final String feedback;
  final bool usedLlm;

  factory EvaluationReport.fromJson(Map<String, dynamic> j) => EvaluationReport(
        id: j['id'] as int? ?? 0,
        score: j['score'] as int? ?? 0,
        grade: j['grade'] as String? ?? 'F',
        passedCases: j['passed_cases'] as int? ?? 0,
        totalCases: j['total_cases'] as int? ?? 0,
        breakdown: (j['breakdown'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(RubricLine.fromJson)
            .toList(),
        transcript: (j['transcript'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(TranscriptItem.fromJson)
            .toList(),
        feedback: j['feedback'] as String? ?? '',
        usedLlm: j['used_llm'] as bool? ?? false,
      );

  @override
  List<Object?> get props => [id, score, grade];
}

// ── Adaptive tutor ──────────────────────────────────────────────────────────
class TutorMessage extends Equatable {
  const TutorMessage({
    required this.id,
    required this.role,
    required this.content,
    this.suggestions = const [],
    this.level = '',
  });

  final int id;
  final String role; // 'user' | 'assistant'
  final String content;
  final List<String> suggestions;
  final String level;

  bool get isUser => role == 'user';

  factory TutorMessage.fromJson(Map<String, dynamic> j) {
    final meta = (j['meta'] as Map?)?.cast<String, dynamic>() ?? const {};
    return TutorMessage(
      id: j['id'] as int? ?? 0,
      role: j['role'] as String? ?? 'assistant',
      content: j['content'] as String? ?? '',
      suggestions: (meta['suggestions'] as List? ?? []).map((e) => '$e').toList(),
      level: meta['level'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [id, role, content];
}

class TutorThread extends Equatable {
  const TutorThread({
    required this.id,
    this.title = '',
    this.level = 'beginner',
    this.messages = const [],
  });

  final int id;
  final String title;
  final String level;
  final List<TutorMessage> messages;

  factory TutorThread.fromJson(Map<String, dynamic> j) => TutorThread(
        id: j['id'] as int,
        title: j['title'] as String? ?? '',
        level: j['level'] as String? ?? 'beginner',
        messages: (j['messages'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(TutorMessage.fromJson)
            .toList(),
      );

  @override
  List<Object?> get props => [id, level, messages];
}
