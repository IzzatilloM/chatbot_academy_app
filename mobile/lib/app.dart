import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'injection/injection.dart';
import 'presentation/cubits/auth/auth_cubit.dart';
import 'presentation/routes/app_router.dart';

/// Root application widget. Provides the global [AuthCubit] (kicking off the
/// session restore) and wires GoRouter navigation with a dark-first theme.
class ChatBotAcademyApp extends StatelessWidget {
  const ChatBotAcademyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>.value(
      value: sl<AuthCubit>()..bootstrap(),
      child: MaterialApp.router(
        title: 'ChatBot Academy',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
