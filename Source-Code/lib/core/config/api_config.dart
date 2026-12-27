import 'package:flutter/foundation.dart';

/// Centralized API endpoint configuration for ReadyAll.
///
/// Pass a production or LAN IP URL at build/run time using:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.x.x:3000`
/// `flutter build apk --release --dart-define=API_BASE_URL=https://api.yourdomain.com`
abstract final class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Default base URL resolved without hardcoding localhost for production.
  /// - Uses `--dart-define=API_BASE_URL=...` when provided.
  /// - In debug/dev on Android emulator, defaults to `http://10.0.2.2:3000`.
  /// - In debug/dev on Web/Desktop, defaults to `http://127.0.0.1:3000`.
  static String get defaultBaseUrl {
    if (_envBaseUrl.trim().isNotEmpty) {
      return normalize(_envBaseUrl);
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://127.0.0.1:3000';
  }

  /// Normalizes a user- or env-supplied URL (strips trailing slash).
  static String normalize(String url) {
    String trimmed = url.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  static bool isValidBaseUrl(String url) {
    final String normalized = normalize(url);
    final Uri? uri = Uri.tryParse(normalized);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  /// True if [url] uses HTTPS and is NOT a local/private development address.
  static bool isPublicHttpsUrl(String url) {
    final String normalized = normalize(url);
    final Uri? uri = Uri.tryParse(normalized);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return false;
    }
    final String host = uri.host.toLowerCase();
    if (host == 'localhost' ||
        host == '127.0.0.1' ||
        host.startsWith('10.') ||
        host.startsWith('192.168.') ||
        RegExp(r'^172\.(1[6-9]|2\d|3[01])\.').hasMatch(host)) {
      return false;
    }
    return true;
  }

  /// True only when a public HTTPS backend URL was compiled into this build.
  static bool get isProductionConfigured => isPublicHttpsUrl(defaultBaseUrl);
}
