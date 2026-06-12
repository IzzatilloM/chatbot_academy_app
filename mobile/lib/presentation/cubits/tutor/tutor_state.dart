part of 'tutor_cubit.dart';

enum TutorStatus { initial, loading, ready, error }

class TutorState extends Equatable {
  const TutorState({
    this.status = TutorStatus.initial,
    this.threadId,
    this.level = 'beginner',
    this.messages = const [],
    this.sending = false,
    this.message,
  });

  final TutorStatus status;
  final int? threadId;
  final String level;
  final List<TutorMessage> messages;
  final bool sending;
  final String? message;

  /// Suggestions to surface come from the most recent assistant turn.
  List<String> get suggestions {
    for (final m in messages.reversed) {
      if (!m.isUser && m.suggestions.isNotEmpty) return m.suggestions;
    }
    return const [];
  }

  TutorState copyWith({
    TutorStatus? status,
    int? threadId,
    String? level,
    List<TutorMessage>? messages,
    bool? sending,
    String? message,
  }) =>
      TutorState(
        status: status ?? this.status,
        threadId: threadId ?? this.threadId,
        level: level ?? this.level,
        messages: messages ?? this.messages,
        sending: sending ?? this.sending,
        message: message,
      );

  @override
  List<Object?> get props => [status, threadId, level, messages, sending, message];
}
