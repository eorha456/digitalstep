import 'package:flutter/material.dart';
import 'app_config.dart';

/// 앱 전체 공용 스타일 (웹의 공용 CSS 역할)
class AppTheme {
  AppTheme._();

  static const Color primary = Color(0xFF1E5AA8);
  static const Color surfaceTint = Color(0xFFEEF4FF);
  static const Color hintBg = Color(0xFFFFF3CD);
  static const Color hintBorder = Color(0xFFD99A00);
  static const Color mistakeBg = Color(0xFFFFE5E5);
  static const Color mistakeBorder = Color(0xFFD32F2F);
  static const Color success = Color(0xFF2E7D32);
  static const Color mutedText = Color(0xFF5A6577);

  static const double pagePadding = 20;
  static const double cardRadius = 16;
  static const double buttonRadius = 14;

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
      ),
      scaffoldBackgroundColor: const Color(0xFFF7F9FC),
      appBarTheme: const AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, AppConfig.minButtonHeight + 8),
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          fontSize: AppConfig.titleFontSize,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
        bodyLarge: TextStyle(
          fontSize: AppConfig.bodyFontSize,
          height: 1.4,
          color: Colors.black87,
        ),
        bodyMedium: TextStyle(
          fontSize: 16,
          height: 1.4,
          color: mutedText,
        ),
      ),
    );
  }
}
