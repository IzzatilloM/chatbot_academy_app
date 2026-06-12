part of 'lab_cubit.dart';

enum LabStatus { initial, loading, loaded, error }

class LabState extends Equatable {
  const LabState({
    this.status = LabStatus.initial,
    this.templates = const [],
    this.projects = const [],
    this.message,
  });

  final LabStatus status;
  final List<ProjectTemplate> templates;
  final List<BotProject> projects;
  final String? message;

  LabState copyWith({
    LabStatus? status,
    List<ProjectTemplate>? templates,
    List<BotProject>? projects,
    String? message,
  }) =>
      LabState(
        status: status ?? this.status,
        templates: templates ?? this.templates,
        projects: projects ?? this.projects,
        message: message,
      );

  @override
  List<Object?> get props => [status, templates, projects, message];
}
