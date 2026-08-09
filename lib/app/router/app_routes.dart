/// 路由路徑常數（集中管理，避免散落字串／hard code）。
abstract final class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String scanPreview = '/scan/preview';
  // 後續里程碑：documentCenter、categories、favorites、settings
}
