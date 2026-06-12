import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/assistant_models.dart';

/// Talks to /assistant/ — tutor, bot projects, evaluation, templates.
class AssistantRemoteDataSource {
  AssistantRemoteDataSource(this._client);

  final DioClient _client;

  List _unwrap(dynamic data) => (data is Map && data['results'] is List)
      ? data['results'] as List
      : (data as List);

  // ── Templates (no-code ↔ code) ────────────────────────────────────────
  Future<List<ProjectTemplate>> fetchTemplates() async {
    final res = await _client.dio.get(ApiConstants.templates);
    return _unwrap(res.data)
        .map((e) => ProjectTemplate.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ProjectTemplate> fetchTemplate(String slug) async {
    final res = await _client.dio.get(ApiConstants.templateDetail(slug));
    return ProjectTemplate.fromJson(res.data as Map<String, dynamic>);
  }

  // ── Bot projects ───────────────────────────────────────────────────────
  Future<List<BotProject>> fetchProjects() async {
    final res = await _client.dio.get(ApiConstants.botProjects);
    return _unwrap(res.data)
        .map((e) => BotProject.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<BotProject> fetchProject(int id) async {
    final res = await _client.dio.get(ApiConstants.botProjectDetail(id));
    return BotProject.fromJson(res.data as Map<String, dynamic>);
  }

  Future<BotProject> createFromTemplate(String slug, {String? name}) async {
    final res = await _client.dio.post(
      ApiConstants.botFromTemplate,
      data: {'template': slug, if (name != null) 'name': name},
    );
    return BotProject.fromJson(res.data as Map<String, dynamic>);
  }

  /// PATCH the bot definition (intents + fallback) back to the server.
  Future<BotProject> updateProject(
    int id, {
    String? name,
    List<BotIntent>? intents,
    String? fallbackResponse,
  }) async {
    final res = await _client.dio.patch(
      ApiConstants.botProjectDetail(id),
      data: {
        if (name != null) 'name': name,
        if (intents != null) 'intents': intents.map((e) => e.toJson()).toList(),
        if (fallbackResponse != null) 'fallback_response': fallbackResponse,
      },
    );
    return BotProject.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> deleteProject(int id) =>
      _client.dio.delete(ApiConstants.botProjectDetail(id));

  /// Run the learner's bot once (live test chat).
  Future<BotReply> chat(int id, String message) async {
    final res = await _client.dio.post(
      ApiConstants.botChat(id),
      data: {'message': message},
    );
    return BotReply.fromJson(res.data as Map<String, dynamic>);
  }

  /// Trigger the evaluator chatbot and get a fresh report.
  Future<EvaluationReport> evaluate(int id) async {
    final res = await _client.dio.post(ApiConstants.botEvaluate(id));
    return EvaluationReport.fromJson(res.data as Map<String, dynamic>);
  }

  /// Generated Python (no-code → code) for the learner's bot.
  Future<String> fetchCode(int id) async {
    final res = await _client.dio.get(ApiConstants.botCode(id));
    return res.data['code'] as String? ?? '';
  }

  // ── Adaptive tutor ─────────────────────────────────────────────────────
  Future<List<TutorThread>> fetchThreads() async {
    final res = await _client.dio.get(ApiConstants.tutorThreads);
    return _unwrap(res.data)
        .map((e) => TutorThread.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TutorThread> createThread() async {
    final res = await _client.dio.post(ApiConstants.tutorThreads, data: {});
    return TutorThread.fromJson(res.data as Map<String, dynamic>);
  }

  Future<TutorMessage> sendMessage(int threadId, String content) async {
    final res = await _client.dio.post(
      ApiConstants.tutorMessage(threadId),
      data: {'content': content},
    );
    return TutorMessage.fromJson(res.data['message'] as Map<String, dynamic>);
  }
}
