import 'package:flutter/material.dart';

/// 字體排版 token（Material 3 TextTheme 微調）。
///
/// 憲章：一致字體、乾淨高級。大標題收緊字距營造精緻感，
/// 內文放鬆行高以利長文（OCR 結果）閱讀。
/// 以系統字型為基礎（iOS: SF Pro／Android: Roboto；中文由系統字補齊），
/// 僅調整字重／字距／行高，維持跨平台原生質感、避免額外字型資產。
abstract final class AppTypography {
  AppTypography._();

  static const TextTheme textTheme = TextTheme(
    headlineLarge:
        TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.5, height: 1.2),
    headlineMedium:
        TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.3, height: 1.25),
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.2),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontSize: 16, height: 1.5),
    bodyMedium: TextStyle(fontSize: 14, height: 1.45),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1),
  );
}
