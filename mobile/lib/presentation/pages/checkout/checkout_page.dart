import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/models/course_detail_model.dart';
import '../../../injection/injection.dart';
import '../../cubits/auth/auth_cubit.dart';
import '../../cubits/course_detail/course_detail_cubit.dart';

/// Mock checkout that unlocks a paid course. Pick a method, "pay", and the
/// backend records a completed payment + auto-enrolls.
class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key, required this.detail});

  final CourseDetailModel detail;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CourseDetailCubit>(param1: detail.slug),
      child: _CheckoutView(detail: detail),
    );
  }
}

class _CheckoutView extends StatefulWidget {
  const _CheckoutView({required this.detail});
  final CourseDetailModel detail;

  @override
  State<_CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<_CheckoutView> {
  String _method = 'card';

  static const _methods = [
    ('card', 'Bank kartasi', Icons.credit_card_rounded, AppColors.primary),
    ('payme', 'Payme', Icons.account_balance_wallet_rounded, AppColors.info),
    ('click', 'Click', Icons.bolt_rounded, AppColors.accent),
  ];

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    return Scaffold(
      appBar: AppBar(
        title: const Text('To\'lov'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocConsumer<CourseDetailCubit, CourseDetailState>(
        listenWhen: (p, c) => p.action != c.action,
        listener: (context, state) {
          if (state.action == DetailAction.purchased) {
            context.read<AuthCubit>().refreshUser();
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('🎉 To\'lov muvaffaqiyatli! Kurs ochildi.'),
              backgroundColor: AppColors.success,
            ));
            // Return to the (already-mounted) course detail, now unlocked.
            context.pop();
          } else if (state.action == DetailAction.failed) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(state.message ?? 'To\'lov amalga oshmadi'),
              backgroundColor: AppColors.error,
            ));
          }
        },
        builder: (context, state) {
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    _OrderSummary(detail: detail),
                    const SizedBox(height: AppSpacing.lg),
                    Text("To'lov usuli", style: AppTextStyles.h3),
                    const SizedBox(height: AppSpacing.sm),
                    for (final m in _methods)
                      _MethodTile(
                        id: m.$1,
                        label: m.$2,
                        icon: m.$3,
                        color: m.$4,
                        selected: _method == m.$1,
                        onTap: () => setState(() => _method = m.$1),
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    const _SecureNote(),
                  ],
                ),
              ),
              _PayBar(
                price: detail.course.priceLabel,
                loading: state.isWorking,
                onPay: () =>
                    context.read<CourseDetailCubit>().checkout(_method),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.detail});
  final CourseDetailModel detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.rLg,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: AppRadius.rMd,
                ),
                child: const Icon(Icons.smart_toy_rounded, color: Colors.white),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(detail.title,
                        style: AppTextStyles.body1
                            .copyWith(fontWeight: FontWeight.w600),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(
                        '${detail.course.instructorName} · '
                        '${detail.course.lessonsCount} dars',
                        style: AppTextStyles.body2),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.lg, color: AppColors.border),
          _row('Kurs narxi', detail.course.priceLabel),
          const SizedBox(height: 6),
          _row('Chegirma', '0 so\'m'),
          const Divider(height: AppSpacing.lg, color: AppColors.border),
          _row('Jami', detail.course.priceLabel, bold: true),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: bold
                ? AppTextStyles.h3
                : AppTextStyles.body2),
        Text(value,
            style: bold
                ? AppTextStyles.h3.copyWith(color: AppColors.accent)
                : AppTextStyles.body1),
      ],
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.rMd,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 0.5,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: AppSpacing.md),
            Text(label, style: AppTextStyles.body1),
            const Spacer(),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.primary : AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}

class _SecureNote extends StatelessWidget {
  const _SecureNote();
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.lock_rounded, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text('To\'lovlar xavfsiz himoyalangan', style: AppTextStyles.caption),
      ],
    );
  }
}

class _PayBar extends StatelessWidget {
  const _PayBar({
    required this.price,
    required this.loading,
    required this.onPay,
  });

  final String price;
  final bool loading;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg,
          AppSpacing.md + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: AppButton(
        loading ? 'To\'lov amalga oshirilmoqda...' : '$price to\'lash',
        icon: Icons.lock_rounded,
        isLoading: loading,
        onPressed: onPay,
      ),
    );
  }
}
