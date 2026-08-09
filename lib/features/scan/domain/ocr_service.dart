import 'dart:typed_data';

/// OCR 辨識進度（0.0–1.0）與目前階段描述。
///
/// 憲章第 17 條：任何等待都必顯示進度，不讓使用者以為當掉。
class OcrProgress {
  const OcrProgress(this.stage, this.value);

  /// 目前階段（例：載入語言模型、辨識中）——已轉為使用者看得懂的中文。
  final String stage;

  /// 進度比例 0.0–1.0（無法得知時可為 null）。
  final double? value;
}

/// OCR 結果：辨識文字 + 平均信心值（0–100）。
class OcrResult {
  const OcrResult({required this.text, required this.confidence});

  final String text;

  /// 平均信心值 0–100（憲章第 7 條：< 85 提示建議重拍）。
  final double confidence;
}

/// OCR 服務介面（Clean Architecture：presentation 只依賴此抽象）。
///
/// 憲章決策 D4：**裝置端優先、OCR 不外傳**。
/// Web 以 Tesseract.js（WASM，本機執行，圖片不上傳第三方）實作；
/// 未來原生可換 ML Kit 實作同一介面，上層程式不需更動。
abstract interface class OcrService {
  /// 辨識影像文字。
  ///
  /// [imageBytes]：已最佳化的 OCR 影像（灰階/增強）。
  /// [onProgress]：進度回呼（驅動進度條）。
  Future<OcrResult> recognize(
    Uint8List imageBytes, {
    void Function(OcrProgress progress)? onProgress,
  });

  /// 是否為當前平台支援的實作（web 支援；原生 M1 尚未接 ML Kit）。
  bool get isSupported;
}
