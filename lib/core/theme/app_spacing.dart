/// 版面尺寸 token：間距、圓角、動畫時長。
///
/// 產品憲章：一致間距、動畫「少而快」。
/// 全 App 一律引用這裡的值，杜絕 magic number。
library;

/// 8pt 基準間距系統。
abstract final class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// 圓角（高級感偏大圓角）。
abstract final class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 20;
  static const double xl = 28;
  static const double pill = 999;
}

/// 動畫時長（憲章：少、快、不炫技、不影響效率）。
abstract final class AppDurations {
  AppDurations._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
}
