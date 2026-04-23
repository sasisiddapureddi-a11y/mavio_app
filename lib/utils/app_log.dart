import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Debug logging and release-safe Crashlytics reporting.
abstract final class AppLog {
  static void d(String message) {
    if (kDebugMode) debugPrint(message);
  }

  /// Report to Crashlytics in release/profile; no-op in debug to limit noise.
  static Future<void> recordNonFatal(
    Object exception,
    StackTrace stackTrace, {
    String? reason,
  }) async {
    if (kDebugMode) return;
    await FirebaseCrashlytics.instance.recordError(
      exception,
      stackTrace,
      reason: reason,
      fatal: false,
    );
  }
}
