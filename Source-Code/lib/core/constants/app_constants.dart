import 'package:flutter/foundation.dart';

/// Shared constants used across ReadyAll.
abstract final class AppConstants {
  static const String appName = 'ReadyAll';
  static const String appTagline =
      'Personal emergency planner for people with disabilities';
  static const String storageKey = 'readyall_state_v1';
  static const int schemaVersion = 1;

  /// TEMPORARY development-only toggle to skip the login/registration screen
  /// on startup. Disabled by default so normal login appears on launch.
  ///
  /// - Automatically `false` in release builds (`kReleaseMode == true`).
  /// - To enable temporarily during local UI testing, pass:
  ///   `flutter run --dart-define=DEV_SKIP_LOGIN=true`
  static bool get devSkipLogin =>
      !kReleaseMode &&
      const bool.fromEnvironment('DEV_SKIP_LOGIN', defaultValue: false);
}
