import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/image_capture_service.dart';
// 條件匯入：web 走自製手勢安全實作，其餘平台走 image_picker。
import 'image_capture_service_native.dart'
    if (dart.library.js_interop) 'image_capture_service_web.dart';

/// 影像擷取服務的 DI 提供者（手寫 provider，符合零 codegen 決策）。
///
/// 依編譯目標自動選擇實作：web → [WebImageCaptureService]；原生 → [ImagePickerCaptureService]。
final imageCaptureServiceProvider = Provider<ImageCaptureService>(
  (ref) => createImageCaptureService(),
);
