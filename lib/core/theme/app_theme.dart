import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// 應用主題（Material 3，明/暗雙主題）。
///
/// 憲章標竿：Apple／Google Photos／Notion／LINE —— 極簡、乾淨、高級、大量留白。
/// 以單一品牌 seed 生成完整配色，元件細節（卡片/按鈕圓角等）於建立各元件時再擴充，
/// 確保每次改動都能通過 `flutter analyze`（零警告）。
abstract final class AppTheme {
  AppTheme._();

  static ThemeData get light => _base(Brightness.light, AppColors.lightBackground);
  static ThemeData get dark => _base(Brightness.dark, AppColors.darkBackground);

  static ThemeData _base(Brightness brightness, Color background) {
    final ColorScheme scheme =
        ColorScheme.fromSeed(seedColor: AppColors.seed, brightness: brightness);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: AppTypography.textTheme.apply(
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      // 依平台自動調整密度（桌機較緊、觸控較鬆），跨平台一致觀感。
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }
}
