import '../datasources/assistant_remote_datasource.dart';
import '../models/assistant_models.dart';

/// Thin pass-through repository for the assistant features. Kept so the
/// presentation layer depends on an abstraction, matching CourseRepository.
class AssistantRepository {
  AssistantRepository(this._remote);

  final AssistantRemoteDataSource _remote;

  Future<List<ProjectTemplate>> templates() => _remote.fetchTemplates();
  Future<ProjectTemplate> template(String slug) => _remote.fetchTemplate(slug);

  Future<List<BotProject>> projects() => _remote.fetchProjects();
  Future<BotProject> project(int id) => _remote.fetchProject(id);
  Future<BotProject> createFromTemplate(String slug, {String? name}) =>
      _remote.createFromTemplate(slug, name: name);
  Future<BotProject> updateProject(
    int id, {
    String? name,
    List<BotIntent>? intents,
    String? fallbackResponse,
  }) =>
      _remote.updateProject(id,
          name: name, intents: intents, fallbackResponse: fallbackResponse);
  Future<void> deleteProject(int id) => _remote.deleteProject(id);

  Future<BotReply> chat(int id, String message) => _remote.chat(id, message);
  Future<EvaluationReport> evaluate(int id) => _remote.evaluate(id);
  Future<String> code(int id) => _remote.fetchCode(id);

  Future<List<TutorThread>> threads() => _remote.fetchThreads();
  Future<TutorThread> createThread() => _remote.createThread();
  Future<TutorMessage> sendMessage(int threadId, String content) =>
      _remote.sendMessage(threadId, content);
}
