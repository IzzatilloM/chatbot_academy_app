import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/models/assistant_models.dart';
import '../../../injection/injection.dart';
import '../../cubits/bot_builder/bot_builder_cubit.dart';

/// Build a bot in no-code, test it live, run the evaluator, export to Python.
class BotBuilderPage extends StatelessWidget {
  const BotBuilderPage({super.key, required this.projectId});
  final int projectId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BotBuilderCubit>(param1: projectId)..load(),
      child: const _BuilderView(),
    );
  }
}

class _BuilderView extends StatelessWidget {
  const _BuilderView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BotBuilderCubit, BotBuilderState>(
      listenWhen: (a, b) => a.report != b.report && b.report != null,
      listener: (context, state) {
        if (state.report != null) _showReport(context, state.report!);
      },
      builder: (context, state) {
        final cubit = context.read<BotBuilderCubit>();
        if (state.status == BuilderStatus.loading || state.status == BuilderStatus.initial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }
        if (state.status == BuilderStatus.error) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text('Xatolik: ${state.message ?? ''}', style: AppTextStyles.body2)),
          );
        }
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text(state.project?.name ?? 'Bot quruvchi',
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              actions: [
                if (state.dirty)
                  IconButton(
                    tooltip: 'Saqlash',
                    icon: state.saving
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.save_rounded),
                    onPressed: state.saving ? null : cubit.save,
                  ),
                IconButton(
                  tooltip: 'Python kodi',
                  icon: const Icon(Icons.code_rounded),
                  onPressed: () => _showCode(context, cubit),
                ),
              ],
              bottom: const TabBar(
                indicatorColor: AppColors.primary,
                labelColor: AppColors.textPrimary,
                unselectedLabelColor: AppColors.textSecondary,
                tabs: [
                  Tab(text: 'Quruvchi (No-code)'),
                  Tab(text: 'Sinab ko‘rish'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _BuilderTab(state: state),
                const _TestTab(),
              ],
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: AppButton(
                  state.evaluating ? 'Baholanmoqda...' : 'Botni baholash 🤖',
                  icon: Icons.fact_check_rounded,
                  isLoading: state.evaluating,
                  onPressed: cubit.evaluate,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Tab 1: no-code intent editor ────────────────────────────────────────────
class _BuilderTab extends StatelessWidget {
  const _BuilderTab({required this.state});
  final BotBuilderState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BotBuilderCubit>();
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text('Intentlar', style: AppTextStyles.h3),
        Text('Har bir intent: foydalanuvchi nima yozsa → bot nima javob beradi.',
            style: AppTextStyles.body2),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < state.intents.length; i++)
          _IntentCard(
            intent: state.intents[i],
            onEdit: () => _editIntent(context, cubit, index: i, existing: state.intents[i]),
            onDelete: () => cubit.removeIntent(i),
          ),
        const SizedBox(height: AppSpacing.sm),
        AppButton.outline(
          'Intent qo‘shish',
          icon: Icons.add_rounded,
          onPressed: () => _editIntent(context, cubit),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Fallback (tushunmaganda)', style: AppTextStyles.h3),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          initialValue: state.fallback,
          style: AppTextStyles.body1,
          maxLines: 2,
          cursorColor: AppColors.primary,
          onChanged: cubit.setFallback,
          decoration: const InputDecoration(
            filled: true,
            fillColor: AppColors.surface,
            hintText: 'Kechirasiz, tushunmadim...',
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}

class _IntentCard extends StatelessWidget {
  const _IntentCard({required this.intent, required this.onEdit, required this.onDelete});
  final BotIntent intent;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
          Row(
            children: [
              const Icon(Icons.bolt_rounded, color: AppColors.primaryLight, size: 18),
              const SizedBox(width: 6),
              Expanded(child: Text(intent.label,
                  style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600))),
              if (intent.required)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.16),
                    borderRadius: AppRadius.rSm),
                  child: Text('majburiy',
                      style: AppTextStyles.caption.copyWith(color: AppColors.secondary)),
                ),
              IconButton(icon: const Icon(Icons.edit_rounded, size: 18), onPressed: onEdit),
              IconButton(icon: const Icon(Icons.delete_outline_rounded, size: 18), onPressed: onDelete),
            ],
          ),
          Text('${intent.patterns.length} pattern · ${intent.responses.length} javob',
              style: AppTextStyles.body2),
        ],
      ),
    );
  }
}

Future<void> _editIntent(BuildContext context, BotBuilderCubit cubit,
    {int? index, BotIntent? existing}) async {
  final nameCtl = TextEditingController(text: existing?.display ?? '');
  final keyCtl = TextEditingController(text: existing?.name ?? '');
  final patternsCtl = TextEditingController(text: existing?.patterns.join('\n') ?? '');
  final responsesCtl = TextEditingController(text: existing?.responses.join('\n') ?? '');

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.rXl),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.md, right: AppSpacing.md, top: AppSpacing.md,
        bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.md,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(
              color: AppColors.border, borderRadius: AppRadius.rFull))),
            const SizedBox(height: AppSpacing.md),
            Text(index == null ? 'Yangi intent' : 'Intentni tahrirlash', style: AppTextStyles.h3),
            const SizedBox(height: AppSpacing.md),
            _sheetField('Nomi (masalan: Ish vaqti)', nameCtl),
            _sheetField('Kalit (lotin, masalan: ish_vaqti)', keyCtl),
            _sheetField('Patternlar (har birini yangi qatorga)', patternsCtl, lines: 4),
            _sheetField('Javoblar (har birini yangi qatorga)', responsesCtl, lines: 3),
            const SizedBox(height: AppSpacing.md),
            AppButton('Saqlash', icon: Icons.check_rounded, onPressed: () {
              final patterns = patternsCtl.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
              final responses = responsesCtl.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
              var key = keyCtl.text.trim();
              if (key.isEmpty) key = 'intent_${DateTime.now().millisecondsSinceEpoch}';
              cubit.upsertIntent(
                BotIntent(
                  name: key,
                  display: nameCtl.text.trim(),
                  patterns: patterns,
                  responses: responses,
                  required: existing?.required ?? false,
                ),
                index: index,
              );
              Navigator.of(ctx).pop();
            }),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    ),
  );
}

Widget _sheetField(String label, TextEditingController ctl, {int lines = 1}) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.body2),
          const SizedBox(height: 4),
          TextField(
            controller: ctl,
            style: AppTextStyles.body1,
            maxLines: lines,
            cursorColor: AppColors.primary,
            decoration: const InputDecoration(filled: true, fillColor: AppColors.surfaceVariant),
          ),
        ],
      ),
    );

// ── Tab 2: live test chat (chat with your own bot) ──────────────────────────
class _TestTab extends StatefulWidget {
  const _TestTab();
  @override
  State<_TestTab> createState() => _TestTabState();
}

class _TestTabState extends State<_TestTab> {
  final _controller = TextEditingController();
  final List<(bool, String, BotReply?)> _log = [];
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _log.add((true, text, null));
      _busy = true;
    });
    _controller.clear();
    final reply = await context.read<BotBuilderCubit>().testChat(text);
    if (!mounted) return;
    setState(() {
      _log.add((false, reply?.reply ?? 'Xatolik', reply));
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.sm),
          color: AppColors.surfaceVariant,
          child: Text('Bu yerda botingiz haqiqatan javob beradi. Sinab ko‘ring 👇',
              style: AppTextStyles.body2, textAlign: TextAlign.center),
        ),
        Expanded(
          child: _log.isEmpty
              ? Center(child: Text('Birinchi xabarni yozing', style: AppTextStyles.body2))
              : ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: _log.length,
                  itemBuilder: (context, i) {
                    final (isUser, text, reply) = _log[i];
                    return Align(
                      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                        decoration: BoxDecoration(
                          color: isUser ? AppColors.primary : AppColors.surface,
                          borderRadius: AppRadius.rLg,
                          border: isUser ? null : Border.all(color: AppColors.border, width: 0.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(text, style: AppTextStyles.body1.copyWith(
                                color: isUser ? Colors.white : AppColors.textPrimary)),
                            if (!isUser && reply != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  reply.matched
                                      ? '✓ ${reply.intent} · ${(reply.confidence * 100).round()}%'
                                      : '✗ tushunmadi (fallback)',
                                  style: AppTextStyles.caption.copyWith(
                                    color: reply.matched ? AppColors.accent : AppColors.warning),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  style: AppTextStyles.body1,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  cursorColor: AppColors.primary,
                  decoration: InputDecoration(
                    hintText: 'Botga xabar yozing...',
                    filled: true,
                    fillColor: AppColors.surface,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadius.rFull,
                      borderSide: const BorderSide(color: AppColors.border)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadius.rFull,
                      borderSide: const BorderSide(color: AppColors.primary)),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              GestureDetector(
                onTap: _send,
                child: Container(
                  width: 48, height: 48,
                  decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                  child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

// ── Evaluation report sheet (chatbot baholaydi) ─────────────────────────────
void _showReport(BuildContext context, EvaluationReport report) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.rXl),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (ctx, scroll) => SingleChildScrollView(
        controller: scroll,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(
              color: AppColors.border, borderRadius: AppRadius.rFull))),
            const SizedBox(height: AppSpacing.lg),
            Row(children: [
              _ScoreRing(score: report.score, grade: report.grade),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Baholash natijasi', style: AppTextStyles.h2),
                    const SizedBox(height: 4),
                    Text('${report.passedCases}/${report.totalCases} test muvaffaqiyatli',
                        style: AppTextStyles.body2),
                    if (report.usedLlm)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('🤖 AI tahlili qo‘shildi',
                            style: AppTextStyles.caption.copyWith(color: AppColors.primaryLight)),
                      ),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: AppSpacing.lg),
            Text('Mezonlar bo‘yicha', style: AppTextStyles.h3),
            const SizedBox(height: AppSpacing.sm),
            for (final line in report.breakdown) _RubricRow(line: line),
            const SizedBox(height: AppSpacing.lg),
            Text('Fikr-mulohaza', style: AppTextStyles.h3),
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface, borderRadius: AppRadius.rMd,
                border: Border.all(color: AppColors.border, width: 0.5)),
              child: Text(report.feedback, style: AppTextStyles.body1),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton('Yopish', onPressed: () => Navigator.of(ctx).pop()),
          ],
        ),
      ),
    ),
  );
}

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.score, required this.grade});
  final int score;
  final String grade;
  @override
  Widget build(BuildContext context) {
    final color = score >= 80 ? AppColors.accent : score >= 60 ? AppColors.warning : AppColors.error;
    return SizedBox(
      width: 84, height: 84,
      child: Stack(alignment: Alignment.center, children: [
        SizedBox(
          width: 84, height: 84,
          child: CircularProgressIndicator(
            value: score / 100, strokeWidth: 7,
            backgroundColor: AppColors.surfaceVariant,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$score', style: AppTextStyles.h2.copyWith(color: color)),
          Text(grade, style: AppTextStyles.caption.copyWith(color: color)),
        ]),
      ]),
    );
  }
}

class _RubricRow extends StatelessWidget {
  const _RubricRow({required this.line});
  final RubricLine line;
  @override
  Widget build(BuildContext context) {
    final ratio = line.max == 0 ? 0.0 : line.earned / line.max;
    final color = ratio >= 0.8 ? AppColors.accent : ratio >= 0.5 ? AppColors.warning : AppColors.error;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(line.name, style: AppTextStyles.body1)),
            Text('${line.earned.toStringAsFixed(0)}/${line.max}',
                style: AppTextStyles.body2.copyWith(color: color, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: AppRadius.rFull,
            child: LinearProgressIndicator(
              value: ratio, minHeight: 6,
              backgroundColor: AppColors.surfaceVariant,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          if (line.detail.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(line.detail, style: AppTextStyles.caption),
            ),
        ],
      ),
    );
  }
}

// ── Code export sheet (no-code → code) ──────────────────────────────────────
Future<void> _showCode(BuildContext context, BotBuilderCubit cubit) async {
  final messenger = ScaffoldMessenger.of(context);
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.rXl),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (ctx, scroll) => FutureBuilder<String>(
        future: cubit.exportCode(),
        builder: (ctx, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const SizedBox(height: 200, child: Center(
              child: CircularProgressIndicator(color: AppColors.primary)));
          }
          final code = snap.data ?? '';
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(children: [
                  const Icon(Icons.terminal_rounded, color: AppColors.accent, size: 18),
                  const SizedBox(width: 6),
                  Text('bot.py — sizning kodingiz', style: AppTextStyles.h3),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: code));
                      messenger.showSnackBar(const SnackBar(content: Text('Kod nusxalandi 📋')));
                    },
                  ),
                ]),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
                  decoration: BoxDecoration(
                    color: const Color(0xFF11111E), borderRadius: AppRadius.rMd,
                    border: Border.all(color: AppColors.border, width: 0.5)),
                  child: SingleChildScrollView(
                    controller: scroll,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Text(code, style: AppTextStyles.code),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
