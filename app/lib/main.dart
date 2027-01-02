import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/providers.dart';
import 'core/localization.dart';
import 'core/theme/paper_theme.dart';
import 'data/local/connection.dart';
import 'data/repository/amol_repository.dart';
import 'features/navigation/shell.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/splash/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(openAppDatabase())],
      child: const AmolNamaApp(),
    ),
  );
}

class AmolNamaApp extends ConsumerStatefulWidget {
  const AmolNamaApp({super.key});

  @override
  ConsumerState<AmolNamaApp> createState() => _AmolNamaAppState();
}

class _AmolNamaAppState extends ConsumerState<AmolNamaApp>
    with WidgetsBindingObserver {
  bool _bootstrapped = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Returning to the app retries any queued sync (e.g. after the group
    // admin grants access, or connectivity comes back).
    if (state == AppLifecycleState.resumed) {
      attemptAutoSync(ref);
    }
  }

  /// Restore the saved language and any previously signed-in Google session,
  /// then make sure the default amol exist.
  Future<void> _bootstrap() async {
    if (_bootstrapped) return;
    _bootstrapped = true;
    await ref.read(languageProvider.notifier).load();
    try {
      // Silent restore ONLY for users who previously completed sign-in in
      // this app (persisted flag). attemptLightweightAuthentication can
      // otherwise pop the system account picker on every cold start.
      final repo = ref.read(repositoryProvider);
      final wasConnected =
          await repo.getSetting(AmolRepository.googleConnectedKey) == 'true';
      if (wasConnected) {
        final session = await ref.read(googleAuthProvider).restore();
        if (session != null) {
          ref.read(sessionProvider.notifier).set(session);
          await repo.ensureLocalMember(
            email: session.email,
            displayName: session.displayName,
          );
          ref.invalidate(currentMemberProvider);
        }
      }
    } catch (_) {
      // No Google config / not signed in: stay in offline demo mode.
    }
    try {
      await ref.read(defaultAmolProvider.future);
    } catch (_) {
      // Seeding is best-effort; the checklist still offers a manual add.
    }
    // Auto-sync in the background when a Google session + workbook exist.
    // Personal (local-only) users are unaffected: this is a no-op for them.
    attemptAutoSync(ref);
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final languageCode = ref.watch(languageProvider);
    return MaterialApp.router(
      title: L10n.t('app.title', languageCode),
      debugShowCheckedModeBanner: false,
      theme: PaperTheme.light(),
      routerConfig: router,
      locale: Locale(languageCode),
      supportedLocales: const <Locale>[Locale('bn', 'BD'), Locale('en', 'US')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => AppLanguage(
        languageCode: languageCode,
        child: _OnboardingGate(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}

/// Shows the premium splash while the app bootstraps (and for a short
/// minimum beat so the fade-in is visible), then sends a first-time user to
/// onboarding before the shell becomes usable.
class _OnboardingGate extends ConsumerStatefulWidget {
  const _OnboardingGate({required this.child});

  final Widget child;

  @override
  ConsumerState<_OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends ConsumerState<_OnboardingGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _splashController =
      AnimationController(
        vsync: this,
        // Branded splash stays up 4 seconds on cold start (controller-driven,
        // not a Timer, so widget tests settle cleanly).
        duration: const Duration(seconds: 4),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() {});
        }
      });

  bool get _splashDone => _splashController.status == AnimationStatus.completed;

  @override
  void initState() {
    super.initState();
    _splashController.forward();
  }

  @override
  void dispose() {
    _splashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = ref.watch(onboardingDoneProvider);
    if (!_splashDone || done.isLoading) {
      return SplashScreen(controller: _splashController);
    }
    return done.when(
      data: (value) {
        if (value) return widget.child;
        final router = ref.read(appRouterProvider);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (router.routerDelegate.currentConfiguration.uri.path !=
              '/onboarding') {
            router.go('/onboarding');
          }
        });
        return widget.child;
      },
      loading: () => SplashScreen(controller: _splashController),
      error: (_, _) => widget.child,
    );
  }
}
