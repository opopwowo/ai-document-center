import '../domain/image_capture_service.dart';
import 'web_image_capture_service.dart';

/// Web 平台：使用自製、手勢安全的 [WebImageCaptureService]。
ImageCaptureService createImageCaptureService() => WebImageCaptureService();
