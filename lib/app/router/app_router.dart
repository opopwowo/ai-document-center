import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/documents/presentation/document_detail_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/scan/presentation/scan_preview_page.dart';
import 'app_routes.dart';

/// 全域路由（go_router）。以 Riverpod Provider 提供，便於測試與相依注入。
/// 手寫 provider（不使用 codegen，理由見 docs/DECISIONS.md 第 6 點）。
final Provider<GoRouter> routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.scanPreview,
        builder: (context, state) => const ScanPreviewPage(),
      ),
      GoRoute(
        path: AppRoutes.document,
        builder: (context, state) =>
            DocumentDetailPage(documentId: state.pathParameters['id']!),
      ),
    ],
  );
});
