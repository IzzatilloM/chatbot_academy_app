import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../cubits/auth/auth_cubit.dart';
import 'auth_scaffold.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  // Pre-fill demo credentials only while developing; release builds start empty.
  final _email =
      TextEditingController(text: kDebugMode ? 'demo@chatbot.academy' : '');
  final _password = TextEditingController(text: kDebugMode ? 'demo1234' : '');

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      context.read<AuthCubit>().login(_email.text, _password.text);
    }
  }

  /// One-tap demo: fills the seeded demo credentials and signs straight in.
  void _loginDemo() {
    _email.text = 'demo@chatbot.academy';
    _password.text = 'demo1234';
    _submit();
  }

  void _showForgotPassword() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.rLg),
        title: Text('Parolni tiklash', style: AppTextStyles.h3),
        content: Text(
          "Parolni tiklash hozircha ilova ichidan mavjud emas.\n\n"
          "Iltimos, @chatbotacademy_bot Telegram boti orqali "
          "administratorga murojaat qiling.",
          style: AppTextStyles.body1
              .copyWith(color: AppColors.textSecondary, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Tushunarli',
              style: AppTextStyles.button.copyWith(color: AppColors.primaryLight),
            ),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded,
                color: Colors.white, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.rMd),
        margin: const EdgeInsets.all(AppSpacing.md),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (p, c) => c.message != null && p.message != c.message,
        listener: (context, state) => _showError(state.message!),
        builder: (context, state) {
          return Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Center(child: AppLogo(size: 72)),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Xush kelibsiz 👋',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.h1.copyWith(fontSize: 26),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Davom etish uchun hisobingizga kiring',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body2,
                ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  label: 'Email',
                  hint: 'email@example.com',
                  controller: _email,
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: (v) => (v == null || !v.contains('@'))
                      ? "To'g'ri email kiriting"
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Parol',
                  hint: '••••••••',
                  controller: _password,
                  icon: Icons.lock_outline_rounded,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: (_) => _submit(),
                  validator: (v) => (v == null || v.length < 6)
                      ? "Parol kamida 6 ta belgi"
                      : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: AppButton.text('Parolni unutdingizmi?',
                      onPressed: _showForgotPassword),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  'Kirish',
                  icon: Icons.login_rounded,
                  isLoading: state.isBusy,
                  onPressed: _submit,
                ),
                const SizedBox(height: AppSpacing.lg),
                const OrDivider(),
                const SizedBox(height: AppSpacing.lg),
                AppButton.outline(
                  "Demo hisobda sinab ko'rish",
                  icon: Icons.rocket_launch_rounded,
                  onPressed: state.isBusy ? null : _loginDemo,
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Hisobingiz yo'qmi? ", style: AppTextStyles.body2),
                    GestureDetector(
                      onTap: () => context.push('/register'),
                      child: Text(
                        "Ro'yxatdan o'ting",
                        style: AppTextStyles.body1.copyWith(
                          color: AppColors.primaryLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ]
                  .animate(interval: 60.ms)
                  .fadeIn(duration: 450.ms, curve: Curves.easeOut)
                  .slideY(begin: 0.12, duration: 450.ms, curve: Curves.easeOut),
            ),
          );
        },
      ),
    );
  }
}
