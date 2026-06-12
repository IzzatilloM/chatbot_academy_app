import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../cubits/auth/auth_cubit.dart';
import 'auth_scaffold.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _fullName.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      context.read<AuthCubit>().register(
            email: _email.text,
            username: _username.text,
            fullName: _fullName.text,
            password: _password.text,
            passwordConfirm: _confirm.text,
          );
    }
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
                Align(
                  alignment: Alignment.centerLeft,
                  child: GlassBackButton(onTap: () => context.pop()),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Yangi hisob yarating',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.h1.copyWith(fontSize: 26),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  "AI olamiga birinchi qadamingizni qo'ying",
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body2,
                ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  label: "To'liq ism",
                  hint: 'Ism Familiya',
                  controller: _fullName,
                  icon: Icons.badge_outlined,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'Ismingizni kiriting'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Foydalanuvchi nomi',
                  hint: 'username',
                  controller: _username,
                  icon: Icons.alternate_email_rounded,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'Kamida 3 ta belgi'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Email',
                  hint: 'email@example.com',
                  controller: _email,
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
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
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.length < 8)
                      ? 'Parol kamida 8 ta belgi'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Parolni tasdiqlang',
                  hint: '••••••••',
                  controller: _confirm,
                  icon: Icons.lock_outline_rounded,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: (v) =>
                      v != _password.text ? 'Parollar mos kelmadi' : null,
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  "Ro'yxatdan o'tish",
                  icon: Icons.person_add_alt_rounded,
                  isLoading: state.isBusy,
                  onPressed: _submit,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  "Ro'yxatdan o'tish orqali shartlarga rozilik bildirasiz",
                  style: AppTextStyles.caption,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Hisobingiz bormi? ', style: AppTextStyles.body2),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Text(
                        'Kirish',
                        style: AppTextStyles.body1.copyWith(
                          color: AppColors.primaryLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ]
                  .animate(interval: 50.ms)
                  .fadeIn(duration: 400.ms, curve: Curves.easeOut)
                  .slideY(begin: 0.1, duration: 400.ms, curve: Curves.easeOut),
            ),
          );
        },
      ),
    );
  }
}
