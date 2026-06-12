import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/certificate_model.dart';
import '../../../injection/injection.dart';
import '../../cubits/certificates/certificates_cubit.dart';

/// "Sertifikatlarim" — list of earned certificates.
class CertificatesPage extends StatelessWidget {
  const CertificatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CertificatesCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sertifikatlarim'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: BlocBuilder<CertificatesCubit, CertificatesState>(
          builder: (context, state) {
            if (state.status == CertStatus.loading ||
                state.status == CertStatus.initial) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }
            if (state.certificates.isEmpty) {
              return const _Empty();
            }
            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: state.certificates.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, i) => _CertCard(
                cert: state.certificates[i],
              )
                  .animate()
                  .fadeIn(delay: (60 * i).ms, duration: 350.ms)
                  .slideY(begin: 0.1),
            );
          },
        ),
      ),
    );
  }
}

class _CertCard extends StatelessWidget {
  const _CertCard({required this.cert});
  final CertificateModel cert;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/certificate', extra: cert),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: AppRadius.rLg,
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withValues(alpha: 0.18),
              AppColors.secondary.withValues(alpha: 0.10),
            ],
          ),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.workspace_premium_rounded,
                  color: Colors.white, size: 28),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cert.courseTitle,
                      style: AppTextStyles.body1
                          .copyWith(fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text('№ ${cert.certificateNumber}',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.primaryLight)),
                  Text(cert.issuedDateShort, style: AppTextStyles.caption),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.workspace_premium_outlined,
                  size: 48, color: AppColors.warning),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Hali sertifikat yo\'q', style: AppTextStyles.h2),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Kursni 100% yakunlang va\nbu yerda sertifikatingiz paydo bo\'ladi',
              style: AppTextStyles.body2,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
