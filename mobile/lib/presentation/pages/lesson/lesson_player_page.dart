import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/models/lesson_model.dart';
import '../../cubits/course_detail/course_detail_cubit.dart';

/// Arguments handed to the lesson player route. The [cubit] is the same
/// instance that drives the course detail page (which stays mounted beneath
/// this route), so marking a lesson complete refreshes the detail too.
class LessonPlayerArgs {
  const LessonPlayerArgs({
    required this.slug,
    required this.lessons,
    required this.startLesson,
    required this.cubit,
  });

  final String slug;
  final List<LessonModel> lessons;
  final LessonModel startLesson;
  final CourseDetailCubit cubit;
}

class LessonPlayerPage extends StatefulWidget {
  const LessonPlayerPage({super.key, required this.args});

  final LessonPlayerArgs args;

  @override
  State<LessonPlayerPage> createState() => _LessonPlayerPageState();
}

class _LessonPlayerPageState extends State<LessonPlayerPage> {
  late YoutubePlayerController _controller;
  late LessonModel _current;
  late final Set<int> _completed;
  bool _markedThisLesson = false;

  List<LessonModel> get _lessons => widget.args.lessons;

  @override
  void initState() {
    super.initState();
    _completed = {...widget.args.cubit.state.detail?.completedLessonIds ?? []};
    _current = widget.args.startLesson;
    _markedThisLesson = _completed.contains(_current.id);
    _controller = YoutubePlayerController.fromVideoId(
      videoId: _current.youtubeVideoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        strictRelatedVideos: true,
      ),
    );
    _controller.stream.listen((value) {
      if (value.playerState == PlayerState.ended && !_markedThisLesson) {
        _markComplete();
      }
    });
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  void _switchTo(LessonModel lesson) {
    if (lesson.isLocked || lesson.youtubeVideoId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('🔒 Bu dars qulflangan.'),
        backgroundColor: AppColors.surfaceVariant,
      ));
      return;
    }
    setState(() {
      _current = lesson;
      _markedThisLesson = _completed.contains(lesson.id);
    });
    _controller.loadVideoById(videoId: lesson.youtubeVideoId);
  }

  Future<void> _markComplete() async {
    if (_markedThisLesson) return;
    setState(() {
      _markedThisLesson = true;
      _completed.add(_current.id);
    });
    await widget.args.cubit.markLessonComplete(_current.id);

    final allDone = _lessons
        .where((l) => !l.isLocked)
        .every((l) => _completed.contains(l.id));
    if (allDone && mounted) {
      _showCompletionDialog();
    } else {
      _advance();
    }
  }

  void _advance() {
    final idx = _lessons.indexWhere((l) => l.id == _current.id);
    for (var i = idx + 1; i < _lessons.length; i++) {
      if (!_lessons[i].isLocked) {
        _switchTo(_lessons[i]);
        return;
      }
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.rLg),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(
                gradient: AppColors.accentGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.workspace_premium_rounded,
                  color: Colors.white, size: 36),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Tabriklaymiz! 🎉', style: AppTextStyles.h2),
          ],
        ),
        content: Text(
          'Siz kursni 100% yakunladingiz. Sertifikatingiz "Sertifikatlarim" '
          "bo'limida tayyor!",
          style: AppTextStyles.body2,
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          AppButton(
            'Ajoyib!',
            expand: false,
            onPressed: () {
              Navigator.of(context).pop();
              context.pop();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerScaffold(
      controller: _controller,
      aspectRatio: 16 / 9,
      builder: (context, player) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Dars'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.pop(),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.zero,
                child: player,
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_current.title, style: AppTextStyles.h2),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(Icons.schedule_rounded,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(_current.durationLabel,
                            style: AppTextStyles.body2),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      _markedThisLesson
                          ? 'Yakunlandi ✓'
                          : 'Darsni yakunlash',
                      icon: _markedThisLesson
                          ? Icons.check_circle_rounded
                          : Icons.check_rounded,
                      onPressed: _markedThisLesson ? null : _markComplete,
                    ),
                    if (_current.resources.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Text('Qo\'shimcha materiallar',
                          style: AppTextStyles.h3),
                      const SizedBox(height: AppSpacing.sm),
                      for (final r in _current.resources)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              const Icon(Icons.attach_file_rounded,
                                  size: 16, color: AppColors.primaryLight),
                              const SizedBox(width: AppSpacing.sm),
                              Text(r.label, style: AppTextStyles.body2),
                            ],
                          ),
                        ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    Text('Kurs darslari', style: AppTextStyles.h3),
                    const SizedBox(height: AppSpacing.sm),
                    for (var i = 0; i < _lessons.length; i++)
                      _PlaylistTile(
                        lesson: _lessons[i],
                        index: i + 1,
                        active: _lessons[i].id == _current.id,
                        completed: _completed.contains(_lessons[i].id),
                        onTap: () => _switchTo(_lessons[i]),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PlaylistTile extends StatelessWidget {
  const _PlaylistTile({
    required this.lesson,
    required this.index,
    required this.active,
    required this.completed,
    required this.onTap,
  });

  final LessonModel lesson;
  final int index;
  final bool active;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locked = lesson.isLocked;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: active
              ? AppColors.primary.withValues(alpha: 0.12)
              : AppColors.surface,
          borderRadius: AppRadius.rMd,
          border: Border.all(
            color: active ? AppColors.primary : AppColors.border,
            width: active ? 1.2 : 0.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: completed
                    ? AppColors.accent.withValues(alpha: 0.18)
                    : AppColors.surfaceVariant,
                borderRadius: AppRadius.rSm,
              ),
              alignment: Alignment.center,
              child: Icon(
                completed
                    ? Icons.check_rounded
                    : locked
                        ? Icons.lock_rounded
                        : (active
                            ? Icons.equalizer_rounded
                            : Icons.play_arrow_rounded),
                size: 20,
                color: completed
                    ? AppColors.accent
                    : locked
                        ? AppColors.textHint
                        : AppColors.primaryLight,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text('$index. ${lesson.title}',
                  style: AppTextStyles.body1,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(lesson.durationLabel, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}
