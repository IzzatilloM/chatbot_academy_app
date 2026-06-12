import 'package:equatable/equatable.dart';

/// A single curriculum item. Mirrors the backend `LessonSerializer`.
///
/// [youtubeVideoId] is empty when the lesson is locked — the backend withholds
/// it so the paywall can't be bypassed by reading the API.
class LessonModel extends Equatable {
  const LessonModel({
    required this.id,
    required this.title,
    this.youtubeVideoId = '',
    this.durationSeconds = 0,
    this.durationLabel = '0:00',
    this.order = 0,
    this.isPreview = false,
    this.isLocked = false,
    this.resources = const [],
  });

  final int id;
  final String title;
  final String youtubeVideoId;
  final int durationSeconds;
  final String durationLabel;
  final int order;
  final bool isPreview;
  final bool isLocked;
  final List<LessonResource> resources;

  bool get isPlayable => youtubeVideoId.isNotEmpty;

  factory LessonModel.fromJson(Map<String, dynamic> json) => LessonModel(
        id: json['id'] as int,
        title: json['title'] as String? ?? '',
        youtubeVideoId: json['youtube_video_id'] as String? ?? '',
        durationSeconds: json['duration_seconds'] as int? ?? 0,
        durationLabel: json['duration_label'] as String? ?? '0:00',
        order: json['order'] as int? ?? 0,
        isPreview: json['is_preview'] as bool? ?? false,
        isLocked: json['is_locked'] as bool? ?? false,
        resources: (json['resources'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(LessonResource.fromJson)
            .toList(),
      );

  @override
  List<Object?> get props => [id, isLocked, youtubeVideoId];
}

class LessonResource extends Equatable {
  const LessonResource({required this.label, required this.url});

  final String label;
  final String url;

  factory LessonResource.fromJson(Map<String, dynamic> json) => LessonResource(
        label: json['label'] as String? ?? 'Resurs',
        url: json['url'] as String? ?? '',
      );

  @override
  List<Object?> get props => [label, url];
}
