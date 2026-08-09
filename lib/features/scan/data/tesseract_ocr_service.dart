import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import '../domain/ocr_service.dart';

/// 對應 `web/ocr.js` 的全域函式 `window.docscanOcr(dataUrl, onProgress)`。
@JS('docscanOcr')
external JSPromise<_OcrJsResult> _docscanOcr(
  JSString dataUrl,
  JSFunction onProgress,
);

/// JS 回傳物件 `{ text, confidence }` 的型別視圖。
extension type _OcrJsResult(JSObject _) implements JSObject {
  external JSString get text;
  external JSNumber get confidence;
}

/// Web 版 OCR：橋接 Tesseract.js（本機 WASM，圖片不上傳第三方）。
///
/// 影像以 data URL 傳入 JS，於瀏覽器端辨識；進度經由 JS logger 回呼轉為 [OcrProgress]。
class TesseractOcrService implements OcrService {
  @override
  bool get isSupported => true;

  @override
  Future<OcrResult> recognize(
    Uint8List imageBytes, {
    void Function(OcrProgress progress)? onProgress,
  }) async {
    final String dataUrl = 'data:image/jpeg;base64,${base64Encode(imageBytes)}';

    // 進度回呼：JS 呼叫 (status, progress)；progress<0 代表未知。
    final JSFunction jsProgress = ((JSString status, JSNumber progress) {
      if (onProgress == null) return;
      final double p = progress.toDartDouble;
      onProgress(OcrProgress(_stageLabel(status.toDart), p < 0 ? null : p));
    }).toJS;

    final _OcrJsResult result =
        await _docscanOcr(dataUrl.toJS, jsProgress).toDart;

    return OcrResult(
      text: result.text.toDart.trim(),
      confidence: result.confidence.toDartDouble,
    );
  }

  /// 將 Tesseract 的英文狀態轉為使用者看得懂的中文階段描述。
  String _stageLabel(String status) {
    final String s = status.toLowerCase();
    if (s.contains('recogniz')) return '正在辨識文字…';
    if (s.contains('traineddata') || s.contains('language')) {
      return '下載語言模型（首次較久）…';
    }
    if (s.contains('core')) return '載入 OCR 引擎…';
    if (s.contains('initial')) return '初始化 OCR…';
    return '處理中…';
  }
}

/// Web 平台工廠：回傳 Tesseract.js 實作。
OcrService createOcrService() => TesseractOcrService();
