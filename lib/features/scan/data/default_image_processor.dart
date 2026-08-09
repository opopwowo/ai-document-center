import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../domain/image_processor.dart';

/// 以 `image` 套件實作的跨平台影像最佳化。
///
/// 全部為 CPU 影像運算，抽成 top-level 純函式 [_processBytes] 便於單元測試，
/// 且未來可改以 isolate/worker 執行（web 目前於主執行緒同步跑，尺寸受限故延遲可接受）。
class DefaultImageProcessor implements ImageProcessor {
  const DefaultImageProcessor();

  // 憲章第 9 條：不降畫質但需合理尺寸；下列為「長邊」上限（px）。
  static const int _displayMaxSide = 1600; // 顯示/保存（保清晰、控大小）
  static const int _thumbMaxSide = 320; // 列表縮圖
  static const int _ocrMaxSide = 1600; // OCR 輸入（解析度夠、又不拖慢 Tesseract）

  @override
  Future<ProcessedImage> process(Uint8List rawBytes) async {
    return _processBytes(rawBytes);
  }
}

/// 純函式：解碼 → EXIF 旋轉 → 產生顯示圖/縮圖/OCR 圖。
ProcessedImage _processBytes(Uint8List rawBytes) {
  img.Image? decoded;
  try {
    decoded = img.decodeImage(rawBytes);
  } catch (_) {
    // 某些格式探測器對非影像資料會直接丟例外；一律視為無法解碼。
    decoded = null;
  }
  if (decoded == null) {
    // 交回上層以顯示「無法讀取圖片」的友善訊息。
    throw const FormatException('無法解碼此影像');
  }

  // 1) EXIF 自動旋轉：修正 iPhone 直拍卻橫掉的方向問題。
  final img.Image oriented = img.bakeOrientation(decoded);

  // 2) 顯示/保存圖：等比縮到長邊 <= _displayMaxSide，保彩色，JPEG q88。
  final img.Image displayImage =
      _fitDownscale(oriented, DefaultImageProcessor._displayMaxSide);
  final Uint8List displayBytes =
      Uint8List.fromList(img.encodeJpg(displayImage, quality: 88));

  // 3) 縮圖：長邊 <= _thumbMaxSide，JPEG q78。
  final img.Image thumbImage =
      _fitDownscale(oriented, DefaultImageProcessor._thumbMaxSide);
  final Uint8List thumbBytes =
      Uint8List.fromList(img.encodeJpg(thumbImage, quality: 78));

  // 4) OCR 專用圖（另存、不覆蓋原圖）：灰階 + 提高對比，讓文字邊緣更利於辨識。
  img.Image ocrImage = _fitDownscale(oriented, DefaultImageProcessor._ocrMaxSide);
  ocrImage = img.grayscale(ocrImage);
  ocrImage = img.contrast(ocrImage, contrast: 135); // 100=不變，>100 增強
  final Uint8List ocrBytes =
      Uint8List.fromList(img.encodeJpg(ocrImage, quality: 90));

  return ProcessedImage(
    displayBytes: displayBytes,
    thumbBytes: thumbBytes,
    ocrBytes: ocrBytes,
    width: displayImage.width,
    height: displayImage.height,
  );
}

/// 等比縮小到「長邊 <= [maxSide]」；本來就更小則不放大（不破壞原始清晰度）。
img.Image _fitDownscale(img.Image src, int maxSide) {
  final int longSide = src.width >= src.height ? src.width : src.height;
  if (longSide <= maxSide) return src;
  if (src.width >= src.height) {
    return img.copyResize(src,
        width: maxSide, interpolation: img.Interpolation.average);
  }
  return img.copyResize(src,
      height: maxSide, interpolation: img.Interpolation.average);
}

/// 影像最佳化服務的 DI 提供者（手寫 provider，符合決策 D 第 6 點：零 codegen）。
final imageProcessorProvider = Provider<ImageProcessor>(
  (ref) => const DefaultImageProcessor(),
);
