import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../domain/image_capture_service.dart';

/// 以 image_picker 實作的跨平台影像擷取（iOS／Android／Web 皆支援）。
class ImagePickerCaptureService implements ImageCaptureService {
  ImagePickerCaptureService([ImagePicker? picker])
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<CapturedImage?> capture(ImageCaptureSource source) async {
    final XFile? file = await _picker.pickImage(
      source: source == ImageCaptureSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      imageQuality: 100, // 憲章：保持最高畫質
    );
    if (file == null) return null; // 使用者取消
    final bytes = await file.readAsBytes();
    return CapturedImage(bytes: bytes, name: file.name);
  }
}

/// 影像擷取服務的 DI 提供者（手寫 provider，不使用 codegen）。
final imageCaptureServiceProvider = Provider<ImageCaptureService>(
  (ref) => ImagePickerCaptureService(),
);
