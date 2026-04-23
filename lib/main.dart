import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'config/constants.dart';
import 'config/firebase_options.dart';
import 'config/router.dart';
import 'config/supabase_config.dart';
import 'config/theme.dart';
import 'providers/user_provider.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    FlutterError.onError =
        FirebaseCrashlytics.instance.recordFlutterFatalError;

    await FirebaseCrashlytics.instance
        .setCrashlyticsCollectionEnabled(!kDebugMode);

    WidgetsBinding.instance.platformDispatcher.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      if (kDebugMode) debugPrint('PlatformDispatcher error: $error\n$stack');
      return true;
    };

    bool initOk = false;
    String? initError;

    try {
      await Hive.initFlutter();
      await Hive.openBox(AppConstants.settingsBox);
      await Hive.openBox(AppConstants.downloadsBox);
      await initSupabase();
      initOk = true;
    } catch (e, stack) {
      initError = e.toString();
      if (kDebugMode) debugPrint('Init error: $initError');
      await FirebaseCrashlytics.instance
          .recordError(e, stack, fatal: true);
    }

    runApp(
      initOk
          ? const ProviderScope(child: MavioApp())
          : _InitErrorApp(error: initError ?? 'Startup failed'),
    );
  }, (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    if (kDebugMode) debugPrint('Uncaught error: $error\n$stack');
  });
}

class MavioApp extends ConsumerStatefulWidget {
  const MavioApp({super.key});

  @override
  ConsumerState<MavioApp> createState() => _MavioAppState();
}

class _MavioAppState extends ConsumerState<MavioApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      Future<void> refresh() async {
        try {
          await supabase.auth.refreshSession();
        } catch (e, st) {
          if (kDebugMode) {
            debugPrint('refreshSession: $e');
          } else {
            await FirebaseCrashlytics.instance
                .recordError(e, st, fatal: false);
          }
        }
      }

      refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final languageCode = ref.watch(languageCodeProvider);
    return MaterialApp.router(
      title: 'Mavio',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(languageCode),
      routerConfig: router,
    );
  }
}

class _InitErrorApp extends StatelessWidget {
  final String error;
  const _InitErrorApp({required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF0A0714),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline,
                    color: Color(0xFFFF6B00), size: 56),
                const SizedBox(height: 20),
                const Text(
                  'Mavio failed to start',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Text(
                  error,
                  style: const TextStyle(
                      color: Color(0x99FFFFFF), fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
