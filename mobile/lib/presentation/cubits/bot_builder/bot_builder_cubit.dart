import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/assistant_models.dart';
import '../../../data/repositories/assistant_repository.dart';

part 'bot_builder_state.dart';

/// Drives one bot project: edit intents (no-code), persist, test live, run the
/// evaluator, and export to Python. The working copy of intents lives here;
/// chat/evaluate/code always persist pending edits first so the server-side
/// runtime sees the latest bot.
class BotBuilderCubit extends Cubit<BotBuilderState> {
  BotBuilderCubit(this._repo, this.projectId) : super(const BotBuilderState());

  final AssistantRepository _repo;
  final int projectId;

  Future<void> load() async {
    emit(state.copyWith(status: BuilderStatus.loading));
    try {
      final project = await _repo.project(projectId);
      emit(state.copyWith(
        status: BuilderStatus.ready,
        project: project,
        intents: project.intents,
        fallback: project.fallbackResponse,
        dirty: false,
      ));
    } catch (e) {
      emit(state.copyWith(status: BuilderStatus.error, message: '$e'));
    }
  }

  // ── No-code edits (local working copy) ────────────────────────────────
  void upsertIntent(BotIntent intent, {int? index}) {
    final list = [...state.intents];
    if (index != null && index >= 0 && index < list.length) {
      list[index] = intent;
    } else {
      list.add(intent);
    }
    emit(state.copyWith(intents: list, dirty: true));
  }

  void removeIntent(int index) {
    final list = [...state.intents]..removeAt(index);
    emit(state.copyWith(intents: list, dirty: true));
  }

  void setFallback(String value) =>
      emit(state.copyWith(fallback: value, dirty: true));

  Future<bool> save() async {
    emit(state.copyWith(saving: true));
    try {
      final updated = await _repo.updateProject(
        projectId,
        intents: state.intents,
        fallbackResponse: state.fallback,
      );
      emit(state.copyWith(saving: false, dirty: false, project: updated));
      return true;
    } catch (e) {
      emit(state.copyWith(saving: false, message: '$e'));
      return false;
    }
  }

  Future<void> _ensureSaved() async {
    if (state.dirty) await save();
  }

  // ── Live test (chat with your own bot) ────────────────────────────────
  Future<BotReply?> testChat(String message) async {
    await _ensureSaved();
    try {
      return await _repo.chat(projectId, message);
    } catch (e) {
      emit(state.copyWith(message: '$e'));
      return null;
    }
  }

  // ── Evaluator chatbot ─────────────────────────────────────────────────
  Future<void> evaluate() async {
    await _ensureSaved();
    emit(state.copyWith(evaluating: true));
    try {
      final report = await _repo.evaluate(projectId);
      emit(state.copyWith(evaluating: false, report: report));
    } catch (e) {
      emit(state.copyWith(evaluating: false, message: '$e'));
    }
  }

  // ── No-code → code ────────────────────────────────────────────────────
  Future<String> exportCode() async {
    await _ensureSaved();
    return _repo.code(projectId);
  }
}
