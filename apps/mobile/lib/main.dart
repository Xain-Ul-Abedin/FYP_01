import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/network/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/theme/ink_drop_theme_transition.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/providers/auth_state.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/navigation/presentation/screens/main_navigation_shell.dart';
import 'features/onboarding/presentation/screens/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await SupabaseConfig.initialize();
  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const SyncraApp(),
    ),
  );
}

class SyncraApp extends ConsumerWidget {
  const SyncraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Syncra',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      builder: (context, child) {
        return RepaintBoundary(
          key: InkDropThemeTransition.rootRepaintBoundaryKey,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const AppRootGate(),
    );
  }
}

class AppRootGate extends ConsumerWidget {
  const AppRootGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final prefs = ref.watch(sharedPreferencesProvider);
    final hasCompletedOnboarding = prefs.getBool('syncra_onboarding_completed_v1') ?? false;

    // Fresh install: first time onboarding flow
    if (!hasCompletedOnboarding) {
      return const WelcomeScreen();
    }

    // Active authenticated student / guest session
    if (authState is Authenticated) {
      return const MainNavigationShell();
    }

    // Default: Authenticate with student credentials
    return const LoginScreen();
  }
}
