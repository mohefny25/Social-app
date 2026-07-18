import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Lightweight logging wrapper.
///
/// Replaces scattered `print(...)` calls. In release builds these are no-ops
/// (guarded by [kDebugMode]) so no debug noise ships to production.
class AppLogger {
  const AppLogger._();

  static void debug(Object? message, {String name = 'social_app'}) {
    if (kDebugMode) {
      developer.log(message.toString(), name: name);
    }
  }

  static void error(
    Object? message, {
    Object? error,
    StackTrace? stackTrace,
    String name = 'social_app',
  }) {
    if (kDebugMode) {
      developer.log(
        message.toString(),
        name: name,
        error: error,
        stackTrace: stackTrace,
        level: 1000,
      );
    }
  }
}
