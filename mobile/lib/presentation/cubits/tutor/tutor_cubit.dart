import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/assistant_models.dart';
import '../../../data/repositories/assistant_repository.dart';

part 'tutor_state.dart';

/// Drives the adaptive AI-tutor chat: reuses the latest thread or creates one,
/// streams turns, and tracks the (server-adjusted) difficulty level.
class TutorCubit extends Cubit<TutorState> {
  TutorCubit(this._repo) : super(const TutorState());

  final AssistantRepository _repo;

  Future<void> start() async {
    if (state.status == TutorStatus.loading) return;
    emit(state.copyWith(status: TutorStatus.loading));
    try {
      final threads = await _repo.threads();
      final thread =
          threads.isNotEmpty ? threads.first : await _repo.createThread();
      emit(state.copyWith(
        status: TutorStatus.ready,
        threadId: thread.id,
        level: thread.level,
        messages: thread.messages,
      ));
    } catch (e) {
      emit(state.copyWith(status: TutorStatus.error, message: '$e'));
    }
  }

  Future<void> send(String content) async {
    final id = state.threadId;
    final text = content.trim();
    if (id == null || text.isEmpty || state.sending) return;

    // Optimistically show the learner's turn.
    final pending = TutorMessage(
      id: -DateTime.now().millisecondsSinceEpoch,
      role: 'user',
      content: text,
    );
    emit(state.copyWith(messages: [...state.messages, pending], sending: true));

    try {
      final reply = await _repo.sendMessage(id, text);
      emit(state.copyWith(
        messages: [...state.messages, reply],
        sending: false,
        level: reply.level.isNotEmpty ? reply.level : state.level,
      ));
    } catch (e) {
      emit(state.copyWith(sending: false, message: '$e'));
    }
  }
}
