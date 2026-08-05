import 'package:docscan/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('首頁顯示標題與主要動作按鈕', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: DocScanApp()));
    await tester.pumpAndSettle();

    // 憲章：首頁極簡，主要動作「掃描」須明確可見。
    expect(find.text('文件中心'), findsOneWidget);
    expect(find.text('掃描文件'), findsOneWidget);
  });
}
