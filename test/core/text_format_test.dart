import 'package:docscan/core/util/text_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatDateTime', () {
    test('補零並以 yyyy/MM/dd HH:mm 呈現', () {
      // 以本地時間建構，避免時區位移影響斷言。
      expect(formatDateTime(DateTime(2026, 8, 10, 3, 30)), '2026/08/10 03:30');
      expect(formatDateTime(DateTime(2026, 12, 1, 13, 5)), '2026/12/01 13:05');
    });
  });

  group('deriveTitleFromText', () {
    test('null 或空白回傳空字串', () {
      expect(deriveTitleFromText(null), '');
      expect(deriveTitleFromText('   \n  \n'), '');
    });

    test('取第一段有意義文字', () {
      expect(deriveTitleFromText('多重營養\n打造完整防護'), '多重營養');
      expect(deriveTitleFromText('\n\n  Hello World'), 'Hello World');
    });

    test('過長時截斷到 maxLen', () {
      final String title = deriveTitleFromText('這是一段非常非常非常非常非常長的標題文字內容');
      expect(title.length, lessThanOrEqualTo(18));
    });

    test('略過純符號行，取下一段可讀文字', () {
      expect(deriveTitleFromText('---\n===\n維生素 C'), '維生素 C');
    });
  });
}
