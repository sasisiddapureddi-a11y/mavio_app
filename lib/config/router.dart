import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config/supabase_config.dart';
import '../models/card_model.dart';
import '../providers/app_state_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/otp_screen.dart';
import '../screens/edit/edit_card_screen.dart';
import '../screens/explore/explore_screen.dart';
import '../screens/home/app_shell.dart';
import '../screens/home/home_screen.dart';
import '../screens/onboarding/interests_screen.dart';
import '../screens/onboarding/language_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/wallpaper/wallpaper_screen.dart';

class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(Ref ref) {
    ref.listen<AsyncValue<dynamic>>(authStateProvider, (_, __) {
      notifyListeners();
    });
    ref.listen<bool>(previewModeProvider, (_, __) {
      notifyListeners();
    });
    ref.listen<UserProfileSession>(userProfileProvider, (_, __) {
      notifyListeners();
    });
  }
}

CustomTransitionPage<void> _fadePage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        child: child,
      );
    },
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: notifier,
    redirect: (context, state) {
      final authAsync = ref.read(authStateProvider);
      if (authAsync.isLoading) return null;

      final path = state.matchedLocation;
      final user = supabase.auth.currentUser;
      final isAuthRoute =
          path == '/' || path == '/login' || path.startsWith('/otp');
      final isPreview = ref.read(previewModeProvider);
      final profileSession = ref.read(userProfileProvider);
      final profile = profileSession.profile;
      final profileReady = profileSession.loadAttempted;

      final isShellHome =
          path == '/home' || path.startsWith('/home/');

      if (user == null) {
        if (isPreview &&
            (isShellHome ||
                path == '/language' ||
                path == '/interests' ||
                path == '/wallpaper' ||
                path == '/edit')) {
          return null;
        }
        return isAuthRoute ? null : '/login';
      }

      if (path == '/login' || path == '/otp') {
        if (!profileReady) return null;
        if (profile == null || !profile.isOnboarded) return '/language';
        return '/home';
      }

      final settingsExtra = state.extra == 'settings';
      if ((path == '/language' || path == '/interests') && !settingsExtra) {
        if (profileReady && profile != null && profile.isOnboarded) {
          return '/home';
        }
      }

      if (isShellHome && profileReady) {
        if (profile == null || !profile.isOnboarded) {
          return '/language';
        }
      }

      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: '/otp',
        builder: (_, state) =>
            OtpScreen(phone: state.extra as String? ?? ''),
      ),
      GoRoute(
        path: '/language',
        pageBuilder: (context, state) => _fadePage(
          key: state.pageKey,
          child: LanguageScreen(source: state.extra as String?),
        ),
      ),
      GoRoute(
        path: '/interests',
        pageBuilder: (context, state) => _fadePage(
          key: state.pageKey,
          child: InterestsScreen(source: state.extra as String?),
        ),
      ),

      ShellRoute(
        builder: (context, state, child) => AppShell(
          location: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, __) => const HomeScreen(),
          ),
          GoRoute(
            path: '/home/explore',
            builder: (_, __) => const ExploreScreen(),
          ),
          GoRoute(
            path: '/home/profile',
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),

      GoRoute(
        path: '/edit',
        builder: (_, state) =>
            EditCardScreen(card: state.extra as CardModel),
      ),
      GoRoute(
        path: '/wallpaper',
        builder: (_, state) =>
            WallpaperScreen(card: state.extra as CardModel),
      ),
    ],
    errorBuilder: (_, state) => const Scaffold(
      backgroundColor: Color(0xFF0A0714),
      body: Center(
        child: Text('Page not found',
            style: TextStyle(color: Colors.white)),
      ),
    ),
  );
});
