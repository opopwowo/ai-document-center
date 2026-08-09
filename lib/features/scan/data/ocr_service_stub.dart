import 'dart:typed_data';

import '../domain/ocr_service.dart';

/// 原生（非 web）平台的 OCR 佔位實作。
///
/// 決策 D 與 ROADMAP：原生 OCR 於後續里程碑改接 `google_mlkit_text_recognition`
/// 實作同一 [OcrService] 介面；M1 web 以 Tesseract.js 為主，原生先標記為不支援。
class UnsupportedOcrService implements OcrService {
  const UnsupportedOcrService();

  @override
  bool get isSupported => false;

  @override
  Future<OcrResult> recognize(
    Uint8List imageBytes, {
    void Function(OcrProgress progress)? onProgress,
  }) async {
    throw UnsupportedError('此平台的 OCR 將於後續里程碑（ML Kit）提供。');
  }
}

/// 原生平台工廠：回傳不支援的佔位實作。
OcrService createOcrService() => const UnsupportedOcrService();
