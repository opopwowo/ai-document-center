import 'dart:typed_data';

import 'package:docscan/features/scan/data/default_image_processor.dart';
import 'package:docscan/features/scan/domain/image_processor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  const ImageProcessor processor = DefaultImageProcessor();

  /// 產生一張測試用彩色圖並編碼為 JPG 位元組。
  Uint8List makeJpg(int width, int height) {
    final img.Image image = img.Image(width: width, height: height);
    img.fill(image, color: img.ColorRgb8(240, 240, 240));
    // 畫一個對比方塊，讓灰階/對比處理有內容可作用。
    img.fillRect(image,
        x1: width ~/ 4,
        y1: height ~/ 4,
        x2: width ~/ 2,
        y2: height ~/ 2,
        color: img.ColorRgb8(20, 20, 20));
    return Uint8List.fromList(img.encodeJpg(image, quality: 90));
  }

  test('大圖會被等比縮到長邊 <= 1600、縮圖 <= 320', () async {
    final Uint8List raw = makeJpg(3000, 1500);
    final ProcessedImage result = await processor.process(raw);

    final img.Image display = img.decodeImage(result.displayBytes)!;
    final img.Image thumb = img.decodeImage(result.thumbBytes)!;
    final img.Image ocr = img.decodeImage(result.ocrBytes)!;

    // 顯示圖長邊受限。
    expect(display.width, lessThanOrEqualTo(1600));
    expect(display.height, lessThanOrEqualTo(1600));
    // 縮圖長邊受限。
    final int thumbLong = thumb.width > thumb.height ? thumb.width : thumb.height;
    expect(thumbLong, lessThanOrEqualTo(320));
    // OCR 圖存在且可解碼。
    expect(ocr.width, greaterThan(0));
    // 三種輸出都非空。
    expect(result.displayBytes.isNotEmpty, isTrue);
    expect(result.thumbBytes.isNotEmpty, isTrue);
    expect(result.ocrBytes.isNotEmpty, isTrue);
  });

  test('小圖不會被放大（不破壞原始清晰度）', () async {
    final Uint8List raw = makeJpg(200, 120);
    final ProcessedImage result = await processor.process(raw);
    final img.Image display = img.decodeImage(result.displayBytes)!;
    expect(display.width, 200);
    expect(display.height, 120);
  });

  test('無法解碼的資料丟出 FormatException', () async {
    final Uint8List garbage = Uint8List.fromList(<int>[1, 2, 3, 4, 5]);
    expect(() => processor.process(garbage), throwsA(isA<FormatException>()));
  });
}
