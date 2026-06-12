import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/models/certificate_model.dart';

/// A polished, presentation-grade certificate of completion.
class CertificateDetailPage extends StatelessWidget {
  const CertificateDetailPage({super.key, required this.certificate});

  final CertificateModel certificate;

  void _share() {
    Share.share(
      '🎓 Men "${certificate.courseTitle}" kursini ChatBot Academy\'da '
      'yakunladim!\n\nSertifikat raqami: ${certificate.certificateNumber}\n'
      'Siz ham AI ni o\'rganing 👉 ChatBot Academy',
      subject: 'Mening sertifikatim',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sertifikat'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: _share,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              _CertificateCard(cert: certificate)
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .scale(begin: const Offset(0.94, 0.94)),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                'Ulashish',
                icon: Icons.share_rounded,
                onPressed: _share,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                "Sertifikat haqiqiyligini raqami orqali tekshirish mumkin",
                style: AppTextStyles.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CertificateCard extends StatelessWidget {
  const _CertificateCard({required this.cert});
  final CertificateModel cert;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 0.72,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: AppRadius.rLg,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF15152B), Color(0xFF20143F)],
          ),
          border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.25),
              blurRadius: 40,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Decorative inner frame.
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.primaryLight.withValues(alpha: 0.25)),
                  ),
                ),
              ),
            ),
            // Corner flourishes.
            const _Corner(Alignment.topLeft),
            const _Corner(Alignment.topRight),
            const _Corner(Alignment.bottomLeft),
            const _Corner(Alignment.bottomRight),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Header — brand + title.
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(Icons.smart_toy_rounded,
                                color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text('ChatBot Academy',
                              style: AppTextStyles.body1
                                  .copyWith(fontWeight: FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'SERTIFIKAT',
                        style: AppTextStyles.h1.copyWith(
                          letterSpacing: 6,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('YAKUNLANGANLIGI HAQIDA',
                          style: AppTextStyles.caption
                              .copyWith(letterSpacing: 3)),
                    ],
                  ),
                  // Recipient + course.
                  Column(
                    children: [
                      Text('Ushbu sertifikat',
                          style: AppTextStyles.body2),
                      const SizedBox(height: AppSpacing.sm),
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.primaryGradient.createShader(b),
                        child: Text(
                          cert.recipientName,
                          style: AppTextStyles.h1.copyWith(
                            color: Colors.white,
                            fontSize: 26,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'quyidagi kursni muvaffaqiyatli yakunlaganini\ntasdiqlaydi',
                        style: AppTextStyles.body2,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: AppRadius.rMd,
                          border: Border.all(
                              color:
                                  AppColors.primary.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          cert.courseTitle,
                          style: AppTextStyles.h3,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      if (cert.lessonsCount > 0) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text('${cert.lessonsCount} ta dars · ${cert.categoryName}',
                            style: AppTextStyles.caption),
                      ],
                    ],
                  ),
                  // Seal.
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: AppColors.accentGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.4),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.verified_rounded,
                        color: Colors.white, size: 30),
                  ),
                  // Footer — instructor / date / number.
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _FooterCol(
                            label: "O'qituvchi",
                            value: cert.instructorName.isEmpty
                                ? 'ChatBot Academy'
                                : cert.instructorName,
                          ),
                          _FooterCol(
                            label: 'Sana',
                            value: cert.issuedDateShort,
                            alignEnd: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text('№ ${cert.certificateNumber}',
                          style: AppTextStyles.caption.copyWith(
                              color: AppColors.primaryLight,
                              letterSpacing: 1)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterCol extends StatelessWidget {
  const _FooterCol({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          child: Divider(color: AppColors.border, thickness: 1),
        ),
        Text(value,
            style: AppTextStyles.body2.copyWith(
                color: AppColors.textPrimary, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}

class _Corner extends StatelessWidget {
  const _Corner(this.alignment);
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          Icons.star_rounded,
          size: 14,
          color: AppColors.primaryLight.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}
