import 'package:feedback_app/presentation/bloc/auth/auth_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../di/injection.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_state.dart';
import 'bloc/custom_fields/custom_fields_bloc.dart';
import 'bloc/custom_fields/custom_fields_event.dart';
import 'bloc/feedback/feedback_bloc.dart';
import 'bloc/feedback/feedback_state.dart';
import 'screens/bug_description_screen.dart';
import 'screens/export_screen.dart';
import 'screens/login_screen.dart';
import 'screens/media_collection_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/thank_you_screen.dart';
import 'screens/user_details_screen.dart';
import 'widgets/step_progress.dart';

class FeedbackApp extends StatelessWidget {
  const FeedbackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider>[
        BlocProvider<AuthBloc>(
          create: (_) => sl<AuthBloc>()..add(const AppStarted()),
        ),
        BlocProvider<FeedbackBloc>(
          create: (_) => sl<FeedbackBloc>(),
        ),
        BlocProvider<CustomFieldsBloc>(
          create: (_) => sl<CustomFieldsBloc>()..add(const LoadCustomFields()),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const AuthGate(),
      ),
    );
  }
}

/// Shows the login screen until the owner is authenticated, then the
/// multi-step feedback flow.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          return const HomeFlow();
        }
        return const LoginScreen();
      },
    );
  }
}

/// Scaffold for the feedback flow. The visible step comes from the
/// FeedbackBloc, so the back/forward flow is pure state — no route stack to
/// keep in sync. Steps animate with a fade + slide transition.
class HomeFlow extends StatelessWidget {
  const HomeFlow({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedbackBloc, FeedbackState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(AppConstants.appName),
            actions: <Widget>[
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                tooltip: 'Form settings',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SettingsScreen(),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.file_download_outlined),
                tooltip: 'Export feedback',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ExportScreen(),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout_outlined),
                tooltip: 'Sign out',
                onPressed: () {
                  context.read<AuthBloc>().add(const SignOutRequested());
                },
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: <Widget>[
                if (state.step < 3)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: StepProgress(currentStep: state.step),
                  ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.04, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: _screenForStep(state.step),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _screenForStep(int step) {
    switch (step) {
      case 0:
        return const UserDetailsScreen(key: ValueKey<String>('user-details'));
      case 1:
        return const BugDescriptionScreen(
          key: ValueKey<String>('bug-description'),
        );
      case 2:
        return const MediaCollectionScreen(
          key: ValueKey<String>('media-collection'),
        );
      default:
        return const ThankYouScreen(key: ValueKey<String>('thank-you'));
    }
  }
}
