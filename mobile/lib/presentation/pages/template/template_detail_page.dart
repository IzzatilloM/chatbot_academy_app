import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/models/assistant_models.dart';
import '../../../data/repositories/assistant_repository.dart';
import '../../../injection/injection.dart';
import '../lab/lab_page.dart' show iconForTemplate;

/// The "no-code → kod" bridge: shows ONE bot as visual blocks and as real
/// Python side by side (toggled), then lets the learner start their own copy.
class TemplateDetailPage extends StatefulWidget {
  const TemplateDetailPage({super.key, required this.slug});
  final String slug;

  @override
  State<TemplateDetailPage> createState() => _TemplateDetailPageState();
}

class _TemplateDetailPageState extends State<TemplateDetailPage> {
  final _repo = sl<AssistantRepository>();
  late Future<ProjectTemplate> _future;
  int _view = 0; // 0 = no-code, 1 = code
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    _future = _repo.template(widget.slug);
  }

  Future<void> _start(ProjectTemplate t) async {
    setState(() => _creating = true);
    try {
      final project = await _repo.createFromTemplate(t.slug);
      if (mounted) context.push('/bot/${project.id}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Xatolik: $e')));
      }
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loyiha andozasi')),
      body: FutureBuilder<ProjectTemplate>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (snap.hasError || !snap.hasData) {
            return Center(child: Text('Yuklab bo‘lmadi: ${snap.error}', style: AppTextStyles.body2));
          }
          final t = snap.data!;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    _Header(template: t),
                    const SizedBox(height: AppSpacing.md),
                    if (t.localContext.isNotEmpty) _Info(text: t.localContext),
                    const SizedBox(height: AppSpacing.md),
                    _Toggle(value: _view, onChanged: (v) => setState(() => _view = v)),
                    const SizedBox(height: AppSpacing.md),
                    if (_view == 0)
                      _NoCodeView(intents: t.starterIntents, fallback: t.fallbackResponse)
                    else
                      _CodeView(code: t.pythonCode),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: AppButton(
                    'Shu loyihani boshlash',
                    icon: Icons.rocket_launch_rounded,
                    isLoading: _creating,
                    onPressed: () => _start(t),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.template});
  final ProjectTemplate template;
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.15), borderRadius: AppRadius.rMd),
          child: Icon(iconForTemplate(template.icon), color: AppColors.primaryLight, size: 28),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(template.title, style: AppTextStyles.h2),
              const SizedBox(height: 4),
              Text(template.description, style: AppTextStyles.body2),
            ],
          ),
        ),
      ],
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: AppRadius.rMd,
        border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.public_rounded, color: AppColors.info, size: 18),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: AppTextStyles.body2)),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.rFull,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          _seg('No-code', Icons.widgets_rounded, 0),
          _seg('Kod (Python)', Icons.code_rounded, 1),
        ],
      ),
    );
  }

  Widget _seg(String label, IconData icon, int idx) {
    final active = value == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(idx),
        child: AnimatedContainer(
          duration: AppDurations.fast,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: active ? AppColors.primaryGradient : null,
            borderRadius: AppRadius.rFull,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: active ? Colors.white : AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(label,
                  style: AppTextStyles.body2.copyWith(
                    color: active ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

/// Visual block representation: "Agar foydalanuvchi ... yozsa → javob ber".
class _NoCodeView extends StatelessWidget {
  const _NoCodeView({required this.intents, required this.fallback});
  final List<BotIntent> intents;
  final String fallback;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final intent in intents) _BlockCard(intent: intent),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.rMd,
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
          ),
          child: Row(children: [
            const Icon(Icons.help_outline_rounded, color: AppColors.warning, size: 18),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tushunmasa (fallback)',
                      style: AppTextStyles.caption.copyWith(color: AppColors.warning)),
                  Text(fallback, style: AppTextStyles.body2),
                ],
              ),
            ),
          ]),
        ),
      ],
    );
  }
}

class _BlockCard extends StatelessWidget {
  const _BlockCard({required this.intent});
  final BotIntent intent;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.rMd,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.bolt_rounded, color: AppColors.primaryLight, size: 16),
            const SizedBox(width: 6),
            Text(intent.label, style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: AppSpacing.sm),
          Text('AGAR foydalanuvchi yozsa:', style: AppTextStyles.caption),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final p in intent.patterns)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant, borderRadius: AppRadius.rSm),
                  child: Text(p, style: AppTextStyles.body2),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(children: [
            const Icon(Icons.subdirectory_arrow_right_rounded, size: 14, color: AppColors.accent),
            const SizedBox(width: 4),
            Text('JAVOB BER:', style: AppTextStyles.caption.copyWith(color: AppColors.accent)),
          ]),
          const SizedBox(height: 4),
          for (final r in intent.responses)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('• $r', style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary)),
            ),
        ],
      ),
    );
  }
}

class _CodeView extends StatelessWidget {
  const _CodeView({required this.code});
  final String code;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF11111E),
        borderRadius: AppRadius.rMd,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
            ),
            child: Row(children: [
              const Icon(Icons.terminal_rounded, size: 16, color: AppColors.accent),
              const SizedBox(width: 6),
              Text('bot.py', style: AppTextStyles.body2),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: code));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Kod nusxalandi 📋')),
                  );
                },
                child: const Icon(Icons.copy_rounded, size: 16, color: AppColors.textSecondary),
              ),
            ]),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(code, style: AppTextStyles.code),
            ),
          ),
        ],
      ),
    );
  }
}
