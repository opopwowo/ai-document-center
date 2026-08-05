import 'package:flutter/material.dart';

/// 全域色彩 token（只放原始色彩常數；主題組裝見 `AppTheme`）。
///
/// 產品憲章：介面要「乾淨、高級、大量留白」→ 以中性色為主體，
/// 僅用單一沉穩品牌色點綴，避免多色雜訊。
abstract final class AppColors {
  AppColors._();

  /// 品牌主色（沉穩藍紫）。Material 3 以此 seed 生成完整明/暗配色。
  static const Color seed = Color(0xFF3D5AF1);

  // ── 同步狀態（憲章：🟢 已同步 / 🟡 等待同步 / 🔴 同步失敗）──
  static const Color statusSynced = Color(0xFF2E9E5B);
  static const Color statusPending = Color(0xFFE6A700);
  static const Color statusFailed = Color(0xFFD64545);

  // ── 中性底色微調：比純白/純黑更耐看，強化留白的高級感 ──
  static const Color lightBackground = Color(0xFFFBFBFD);
  static const Color darkBackground = Color(0xFF0F1012);
}
