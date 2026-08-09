import 'dart:typed_data';

/// 影像來源（憲章：可拍照，也可從相簿選）。
enum ImageCaptureSource { camera, gallery }

/// 擷取到的影像。以 bytes 表示，web 與原生皆通用（web 無真實檔案路徑）。
class CapturedImage {
  const CapturedImage({required this.bytes, required this.name});

  final Uint8List bytes;
  final String name;
}

/// 影像擷取服務介面（Clean Architecture：presentation 只依賴此抽象）。
///
/// 平台實作放在 data 層；未來原生可改用 ML Kit 文件掃描器實作同一介面，
/// 不需更動上層程式（符合憲章的模組化、可擴充）。
abstract interface class ImageCaptureService {
  /// 依來源擷取一張影像；使用者取消時回傳 null。
  Future<CapturedImage?> capture(ImageCaptureSource source);
}
