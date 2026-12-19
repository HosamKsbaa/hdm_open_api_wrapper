import 'package:flutter/foundation.dart';

/// Severity levels emitted by [HdmLogger].
enum HdmLoggerMode {
  /// Informational diagnostic messages useful during development.
  debug,

  /// Non-fatal warnings indicating unexpected configuration or usage.
  warning,

  /// Errors and exceptions captured during network or UI operations.
  error,
}

/// Centralized logger bridge used throughout `hdm_open_api_wrapper`.
///
/// Call [setLogger] (or `HOAW.setLogger`) early in app startup to route logs
/// to your preferred logger (e.g., Talker, Crashlytics, Logger). If no custom
/// logger is registered, messages safely fall back to [debugPrint] instead of
/// throwing.
class HdmLogger {
  static void Function(String message, HdmLoggerMode mode, StackTrace? trace)?
  _logger;

  /// Whether a custom logger callback has been registered via [setLogger].
  static bool get isInitialized => _logger != null;

  /// Registers a custom logger callback to receive package log events.
  static void setLogger(
    void Function(String message, HdmLoggerMode mode, StackTrace? trace)
    function,
  ) {
    _logger = function;
  }

  /// Clears any registered logger callback for isolated test runs.
  @visibleForTesting
  static void resetLogger() {
    _logger = null;
  }

  /// Logs [message] at the given [mode] severity with an optional stack [trace].
  ///
  /// When [setLogger] has not been called, safely writes to [debugPrint].
  static void log(String message, HdmLoggerMode mode, [StackTrace? trace]) {
    if (_logger != null) {
      _logger!(message, mode, trace);
      return;
    }

    debugPrint('[HOAW][${mode.name}] $message');
    if (trace != null) {
      debugPrint('$trace');
    }
  }
}
