import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/avatar_widget.dart';
import '../../cubits/auth/auth_cubit.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullName;
  late final TextEditingController _username;
  late final TextEditingController _bio;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthCubit>().state.user;
    _fullName = TextEditingController(text: user?.fullName ?? '');
    _username = TextEditingController(text: user?.username ?? '');
    _bio = TextEditingController(text: user?.bio ?? '');
  }

  @override
  void dispose() {
    _fullName.dispose();
    _username.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final ok = await context.read<AuthCubit>().updateProfile({
      'full_name': _fullName.text.trim(),
      'username': _username.text.trim(),
      'bio': _bio.text.trim(),
    });
    if (!mounted) return;
    setState(() => _saving = false);
    final messenger = ScaffoldMessenger.of(context);
    if (ok) {
      messenger.showSnackBar(const SnackBar(
        content: Text('✅ Profil yangilandi'),
        backgroundColor: AppColors.success,
      ));
      context.pop();
    } else {
      messenger.showSnackBar(const SnackBar(
        content: Text('Profilni yangilab bo\'lmadi'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthCubit>().state.user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profilni tahrirlash'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Stack(
                    children: [
                      AvatarWidget(
                        name: user?.displayName ?? '',
                        imageUrl: user?.avatar,
                        size: 96,
                        borderColor: AppColors.primary,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt_rounded,
                              size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  label: "To'liq ism",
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
                  controller: _username,
                  icon: Icons.alternate_email_rounded,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'Kamida 3 ta belgi'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bio', style: AppTextStyles.body2),
                    const SizedBox(height: AppSpacing.xs),
                    TextFormField(
                      controller: _bio,
                      maxLines: 3,
                      style: AppTextStyles.body1,
                      cursorColor: AppColors.primary,
                      decoration: const InputDecoration(
                        hintText: "O'zingiz haqingizda qisqacha...",
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  'Saqlash',
                  icon: Icons.check_rounded,
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
