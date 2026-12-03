import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  /// Ganti saat run/build:  flutter run --dart-define=API_URL=http://192.168.1.10:3000
  static const String _envUrl = String.fromEnvironment('API_URL');

  /// Base URL backend (tanpa trailing slash, tanpa /api).
  /// - Emulator Android  : 10.0.2.2 (alias localhost komputer)
  /// - Web / iOS simulator / desktop : localhost
  /// - HP fisik          : pakai --dart-define=API_URL=http://IP-LAPTOP:3000
  static String get baseUrl {
    if (_envUrl.isNotEmpty) return _envUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  static String get apiUrl => '$baseUrl/api';
}
