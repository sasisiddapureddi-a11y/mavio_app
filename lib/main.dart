import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'config/router.dart';
import 'config/supabase_config.dart';
import 'config/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Catch Flutter framework errors (widget build errors, etc.)
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
  };

  // Catch all other async/platform errors
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Platform error: $error\n$stack');
    return true; // prevents crash
  };

  bool initOk = false;
  String? initError;

  try {
    await Hive.initFlutter();
    await initSupabase();
    initOk = true;
  } catch (e) {
    initError = e.toString();
    debugPrint('Init error: $initError');
  }

  runApp(
    initOk
        ? const ProviderScope(child: MavioApp())
        : _InitErrorApp(error: initError ?? 'Startup failed'),
  );
}

class MavioApp extends ConsumerWidget {
  const MavioApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Mavio',
      debugShowCheckedModeBanner: false,
      theme: mavioTheme(),
      routerConfig: router,
    );
  }
}

// Shown only if Hive/Supabase init fails — allows user to see what went wrong
// instead of a silent crash.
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
