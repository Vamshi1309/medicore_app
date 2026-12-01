import 'package:flutter/foundation.dart';

/// Debug-only logging for the notification module.
///
/// Never pass notification titles, bodies or data here: they can contain
/// patient information, and device logs are readable by other tools.
void notificationLog(String message, [Object? error]) {
  if (!kDebugMode) return;
  debugPrint(
    error == null
        ? '[Notifications] $message'
        : '[Notifications] $message: ${error.runtimeType}',
  );
}
