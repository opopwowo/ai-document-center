import 'package:image_picker/image_picker.dart';

import '../domain/image_capture_service.dart';

/// 以 image_picker 實作的**原生**（Android／iOS／桌機）影像擷取。
///
/// Web 不走這裡：web 改用 [WebImageCaptureService]（見 `image_capture_service_factory.dart`
/// 的條件匯入），以確保 file input 的 click() 落在 iOS Safari 的使用者手勢內、正常開啟相機/相簿。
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
