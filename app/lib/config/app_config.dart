import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_definedBaseUrl.isNotEmpty) {
      return _definedBaseUrl.endsWith('/')
          ? _definedBaseUrl.substring(0, _definedBaseUrl.length - 1)
          : _definedBaseUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:8080';
    }
    return 'http://10.0.2.2:8080';
  }

  /// Render 무료 플랜 콜드 스타트를 고려한 요청 타임아웃(30초)
  static const Duration requestTimeout = Duration(seconds: 30);

  /// 시니어 가독성 숫자 기준
  static const double bodyFontSize = 18;
  static const double titleFontSize = 24;
  static const double minButtonHeight = 56;
}
