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
import '../screens/downloads/downloads_screen.dart';
import '../screens/edit/edit_card_screen.dart';
import '../screens/explore/explore_screen.dart';
import '../screens/home/app_shell.dart';
import '../screens/home/home_screen.dart';
import '../screens/onboarding/interests_screen.dart';
import '../screens/onboarding/language_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/splash/splash_screen.dart';

class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(Ref ref) {
    ref.listen<AsyncValue<dynamic>>(authStateProvider, (_, __) {
      notifyListeners();
    });
    // Re-evaluate when preview mode changes (e.g. sign-out or preview tap).
    ref.listen<bool>(previewModeProvider, (_, __) {
      notifyListeners();
    });
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: notifier,
    redirect: (context, state) {
      final path = state.matchedLocation;
      final user = supabase.auth.currentUser;
      final isAuthRoute =
          path == '/' || path == '/login' || path.startsWith('/otp');
      final isPreview = ref.read(previewModeProvider);

      if (user == null) {
        // Only allow home/language/interests when user chose preview mode.
        if (isPreview &&
            (path.startsWith('/home') ||
                path == '/language' ||
                path == '/interests')) {
          return null;
        }
        return isAuthRoute ? null : '/login';
      }

      // Logged-in users shouldn't sit on auth screens.
      if (path == '/login' || path == '/otp') {
        final profile = ref.read(userProfileProvider);
        if (profile == null || !profile.isOnboarded) return '/language';
        return '/home';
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
        builder: (_, state) =>
            LanguageScreen(fromSettings: state.extra == 'settings'),
      ),
      GoRoute(
        path: '/interests',
        builder: (_, state) =>
            InterestsScreen(fromSettings: state.extra == 'settings'),
      ),

      // Shell wraps all main tabs — persistent bottom nav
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
            path: '/home/downloads',
            builder: (_, __) => const DownloadsScreen(),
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
