/// 路由路徑常數（集中管理，避免散落字串／hard code）。
abstract final class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String scanPreview = '/scan/preview';

  /// 文件詳情（帶 id 參數）。
  static const String document = '/document/:id';

  /// 產生文件詳情實際路徑。
  static String documentPath(String id) => '/document/$id';
  // 後續里程碑：categories、favorites、settings
}
