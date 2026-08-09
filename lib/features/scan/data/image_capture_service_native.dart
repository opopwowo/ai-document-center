import '../domain/image_capture_service.dart';
import 'image_picker_capture_service.dart';

/// 原生平台（非 web）：使用 image_picker 實作。
ImageCaptureService createImageCaptureService() => ImagePickerCaptureService();
