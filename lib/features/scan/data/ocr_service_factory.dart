import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/ocr_service.dart';
// 條件匯入：web 走 Tesseract.js；原生走佔位（後續接 ML Kit）。
import 'ocr_service_stub.dart'
    if (dart.library.js_interop) 'tesseract_ocr_service.dart';

/// OCR 服務的 DI 提供者（手寫 provider，符合零 codegen 決策）。
final ocrServiceProvider = Provider<OcrService>(
  (ref) => createOcrService(),
);
