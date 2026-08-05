import 'package:docscan/features/documents/domain/entities/color_mode.dart';
import 'package:docscan/features/documents/domain/entities/document.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final Document doc = Document(
    id: 'd1',
    originalImagePath: '/orig/d1.jpg',
    title: '測試文件',
    colorMode: ColorMode.color,
    createdAt: DateTime.utc(2026, 8, 6, 10),
    updatedAt: DateTime.utc(2026, 8, 6, 10),
  );

  test('JSON 往返後與原物件相等', () {
    final Document restored = Document.fromJson(doc.toJson());
    expect(restored, doc);
  });

  test('copyWith 只改指定欄位、且原圖不被覆蓋', () {
    final Document edited =
        doc.copyWith(editedImagePath: '/edited/d1.jpg', isFavorite: true);

    expect(edited.editedImagePath, '/edited/d1.jpg');
    expect(edited.isFavorite, isTrue);
    expect(edited.originalImagePath, doc.originalImagePath); // 憲章：原圖永遠保留
    expect(edited.id, doc.id);
  });

  test('displayImagePath 優先顯示修圖版，否則原圖', () {
    expect(doc.displayImagePath, '/orig/d1.jpg');
    expect(
      doc.copyWith(editedImagePath: '/edited/d1.jpg').displayImagePath,
      '/edited/d1.jpg',
    );
  });
}
