part of 'bot_builder_cubit.dart';

enum BuilderStatus { initial, loading, ready, error }

class BotBuilderState extends Equatable {
  const BotBuilderState({
    this.status = BuilderStatus.initial,
    this.project,
    this.intents = const [],
    this.fallback = '',
    this.dirty = false,
    this.saving = false,
    this.evaluating = false,
    this.report,
    this.message,
  });

  final BuilderStatus status;
  final BotProject? project;
  final List<BotIntent> intents;
  final String fallback;
  final bool dirty;
  final bool saving;
  final bool evaluating;
  final EvaluationReport? report;
  final String? message;

  BotBuilderState copyWith({
    BuilderStatus? status,
    BotProject? project,
    List<BotIntent>? intents,
    String? fallback,
    bool? dirty,
    bool? saving,
    bool? evaluating,
    EvaluationReport? report,
    String? message,
  }) =>
      BotBuilderState(
        status: status ?? this.status,
        project: project ?? this.project,
        intents: intents ?? this.intents,
        fallback: fallback ?? this.fallback,
        dirty: dirty ?? this.dirty,
        saving: saving ?? this.saving,
        evaluating: evaluating ?? this.evaluating,
        report: report ?? this.report,
        message: message,
      );

  @override
  List<Object?> get props =>
      [status, project, intents, fallback, dirty, saving, evaluating, report, message];
}
