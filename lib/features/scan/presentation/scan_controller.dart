import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/image_picker_capture_service.dart';
import '../domain/image_capture_service.dart';

/// 掃描流程狀態。
class ScanState {
  const ScanState({this.isCapturing = false, this.imageBytes, this.error});

  /// 是否正在開啟相機／相簿擷取。
  final bool isCapturing;

  /// 最近一次擷取到的影像（尚未擷取為 null）。
  final Uint8List? imageBytes;

  /// 錯誤訊息（無錯誤為 null）。
  final String? error;

  ScanState copyWith({bool? isCapturing, Uint8List? imageBytes, String? error}) {
    return ScanState(
      isCapturing: isCapturing ?? this.isCapturing,
      imageBytes: imageBytes ?? this.imageBytes,
      error: error, // 每次操作明確帶入，避免殘留舊錯誤
    );
  }
}

/// 掃描控制器（手寫 Riverpod Notifier，不使用 codegen）。
class ScanController extends Notifier<ScanState> {
  @override
  ScanState build() => const ScanState();

  /// 擷取影像；成功回傳 true（供 UI 決定是否導向預覽頁）。
  Future<bool> capture(ImageCaptureSource source) async {
    state = state.copyWith(isCapturing: true, error: null);
    try {
      final image = await ref.read(imageCaptureServiceProvider).capture(source);
      if (image == null) {
        state = state.copyWith(isCapturing: false); // 使用者取消
        return false;
      }
      state = ScanState(isCapturing: false, imageBytes: image.bytes);
      return true;
    } catch (e) {
      state = state.copyWith(isCapturing: false, error: e.toString());
      return false;
    }
  }
}

final scanControllerProvider =
    NotifierProvider<ScanController, ScanState>(ScanController.new);
