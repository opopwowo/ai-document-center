import 'dart:typed_data';

/// 影像最佳化的產物。
///
/// 憲章第 8 條鐵則：**永遠保留原圖、AI 修圖另存新圖**。
/// 故一次擷取產生三種用途分離的影像：
/// - [displayBytes]：矯正方向後、壓縮到合理尺寸的「彩色」圖（保存並顯示；憲章第 9 條保持彩色、不降畫質）。
/// - [thumbBytes]：小尺寸縮圖（文件庫列表用，省記憶體與載入）。
/// - [ocrBytes]：**另外**產生的灰階＋高對比增強圖，**只餵給 OCR、不對外顯示、不覆蓋原圖**
///   （task 五：原始圖片與 OCR 處理圖片分開）。
class ProcessedImage {
  const ProcessedImage({
    required this.displayBytes,
    required this.thumbBytes,
    required this.ocrBytes,
    required this.width,
    required this.height,
  });

  final Uint8List displayBytes;
  final Uint8List thumbBytes;
  final Uint8List ocrBytes;

  /// 顯示圖尺寸（矯正方向、縮放後）。
  final int width;
  final int height;
}

/// 影像最佳化服務介面。
///
/// 純跨平台（以 `image` 套件實作），web 與原生共用同一套邏輯。
abstract interface class ImageProcessor {
  /// 將相機/相簿的原始位元組最佳化為 [ProcessedImage]。
  ///
  /// 步驟：解碼 → EXIF 自動旋轉（修正 iPhone 直拍橫掉）→ 縮放壓縮（保清晰）
  /// →（顯示圖保彩色）／（OCR 圖轉灰階＋增強對比）。
  Future<ProcessedImage> process(Uint8List rawBytes);
}
