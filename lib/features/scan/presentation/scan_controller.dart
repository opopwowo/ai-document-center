import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/util/id_generator.dart';
import '../../documents/data/hive_document_repository.dart';
import '../../documents/domain/entities/color_mode.dart';
import '../../documents/domain/entities/document.dart';
import '../data/default_image_processor.dart';
import '../data/image_capture_service_factory.dart';
import '../data/ocr_service_factory.dart';
import '../domain/image_capture_service.dart';
import '../domain/ocr_service.dart';

/// 掃描流程的階段。
enum ScanPhase {
  /// 尚未開始／已重設。
  idle,

  /// 相機/相簿選取器開啟中（等待使用者拍照或選圖）。
  capturing,

  /// 影像最佳化中（EXIF 旋轉、壓縮、產生 OCR 圖）。
  processing,

  /// 影像就緒，可導向預覽頁。
  captured,

  /// OCR 辨識進行中。
  ocrRunning,

  /// OCR 完成。
  done,

  /// 發生錯誤（見 [ScanState.error]）。
  error,
}

/// 掃描流程狀態（不可變）。
class ScanState {
  const ScanState({
    this.phase = ScanPhase.idle,
    this.displayBytes,
    this.thumbBytes,
    this.ocrBytes,
    this.recognizedText,
    this.confidence,
    this.progress,
    this.error,
    this.sourceName = 'scan.jpg',
  });

  final ScanPhase phase;

  /// 彩色顯示/保存圖（憲章：保留彩色原圖）。
  final Uint8List? displayBytes;

  /// 縮圖（列表用）。
  final Uint8List? thumbBytes;

  /// OCR 專用增強圖（灰階/高對比；不對外顯示）。
  final Uint8List? ocrBytes;

  /// OCR 辨識文字（完成後填入）。
  final String? recognizedText;

  /// OCR 平均信心值 0–100。
  final double? confidence;

  /// OCR 進度。
  final OcrProgress? progress;

  /// 錯誤訊息（使用者可讀）。
  final String? error;

  /// 來源檔名。
  final String sourceName;

  /// 首頁 FAB 是否顯示忙碌（選取器開啟或影像處理中）。
  bool get isBusy => phase == ScanPhase.capturing || phase == ScanPhase.processing;

  /// 信心值偏低（憲章第 7 條：< 85 建議重拍）。
  bool get lowConfidence => confidence != null && confidence! < 85;

  ScanState copyWith({
    ScanPhase? phase,
    Uint8List? displayBytes,
    Uint8List? thumbBytes,
    Uint8List? ocrBytes,
    String? recognizedText,
    double? confidence,
    OcrProgress? progress,
    String? error,
    String? sourceName,
  }) {
    return ScanState(
      phase: phase ?? this.phase,
      displayBytes: displayBytes ?? this.displayBytes,
      thumbBytes: thumbBytes ?? this.thumbBytes,
      ocrBytes: ocrBytes ?? this.ocrBytes,
      recognizedText: recognizedText ?? this.recognizedText,
      confidence: confidence ?? this.confidence,
      progress: progress ?? this.progress,
      error: error,
      sourceName: sourceName ?? this.sourceName,
    );
  }
}

/// 掃描控制器：串接 擷取 → 影像最佳化 → OCR → 儲存（手寫 Riverpod Notifier）。
class ScanController extends Notifier<ScanState> {
  @override
  ScanState build() => const ScanState();

  /// 啟動擷取。
  ///
  /// ★ iOS Safari 手勢關鍵：本方法必須由使用者點擊事件「同步、不 await」地呼叫，
  /// 使 web 擷取服務的 `input.click()` 落在手勢堆疊內（見 [WebImageCaptureService]）。
  /// 方法內先同步取得服務並呼叫 capture()（其 click() 為同步），await 只發生在其後。
  Future<void> startCapture(ImageCaptureSource source) async {
    // 進入忙碌狀態（同步）。
    state = const ScanState(phase: ScanPhase.capturing);

    final ImageCaptureService capture = ref.read(imageCaptureServiceProvider);
    try {
      // capture() 同步觸發選取器後才回傳 Future；await 於此之後才暫停。
      final CapturedImage? image = await capture.capture(source);
      if (image == null) {
        // 使用者取消：安靜回到 idle。
        state = const ScanState(phase: ScanPhase.idle);
        return;
      }

      // 影像最佳化。
      state = state.copyWith(phase: ScanPhase.processing, sourceName: image.name);
      final processed = await ref.read(imageProcessorProvider).process(image.bytes);

      state = ScanState(
        phase: ScanPhase.captured,
        displayBytes: processed.displayBytes,
        thumbBytes: processed.thumbBytes,
        ocrBytes: processed.ocrBytes,
        sourceName: image.name,
      );
    } catch (e) {
      state = state.copyWith(
        phase: ScanPhase.error,
        error: _friendlyCaptureError(e),
      );
    }
  }

  /// 執行 OCR（預覽頁進入時自動呼叫；亦供「重新辨識」）。
  Future<void> runOcr() async {
    final Uint8List? bytes = state.ocrBytes;
    if (bytes == null) return;

    final OcrService ocr = ref.read(ocrServiceProvider);
    if (!ocr.isSupported) {
      state = state.copyWith(
        phase: ScanPhase.error,
        error: '此平台的文字辨識尚未支援，請改用最新版 Safari 或 Chrome。',
      );
      return;
    }

    state = state.copyWith(
      phase: ScanPhase.ocrRunning,
      progress: const OcrProgress('準備辨識…', null),
      error: null,
    );
    try {
      final OcrResult result = await ocr.recognize(
        bytes,
        onProgress: (OcrProgress p) {
          // 僅在辨識階段更新，避免覆寫終態。
          if (state.phase == ScanPhase.ocrRunning) {
            state = state.copyWith(progress: p);
          }
        },
      );
      state = state.copyWith(
        phase: ScanPhase.done,
        recognizedText: result.text,
        confidence: result.confidence,
      );
    } catch (e) {
      state = state.copyWith(
        phase: ScanPhase.error,
        error: '文字辨識失敗：${_friendlyOcrError(e)}',
      );
    }
  }

  /// 儲存為文件；回傳文件 id。
  Future<String> save({required String title, required String text}) async {
    final Uint8List? display = state.displayBytes;
    final Uint8List? thumb = state.thumbBytes;
    if (display == null || thumb == null) {
      throw StateError('沒有可儲存的影像');
    }
    final String id = generateId();
    final DateTime now = DateTime.now();
    final Document doc = Document(
      id: id,
      originalImagePath: 'orig:$id', // 邏輯 key（實際位元組存於 repository）
      title: title.trim().isEmpty ? '未命名文件' : title.trim(),
      ocrText: text,
      colorMode: ColorMode.color,
      createdAt: now,
      updatedAt: now,
    );
    await ref.read(documentRepositoryProvider).save(
          doc,
          originalBytes: display,
          thumbnailBytes: thumb,
        );
    return id;
  }

  /// 重設流程（離開預覽頁時呼叫）。
  void reset() => state = const ScanState();

  String _friendlyCaptureError(Object e) {
    // 影像解碼失敗（例如非影像檔）。
    if (e is FormatException) {
      return '這張圖片無法讀取，請改拍一張或選擇其他照片。';
    }
    return '無法取得影像，請再試一次。';
  }

  String _friendlyOcrError(Object e) {
    final String msg = e.toString();
    if (msg.contains('函式庫') || msg.toLowerCase().contains('network')) {
      return '無法載入 OCR 資源，請確認網路連線後再試。';
    }
    return '這張圖片文字不夠清楚，可以重新拍攝或重新選擇圖片。';
  }
}

final scanControllerProvider =
    NotifierProvider<ScanController, ScanState>(ScanController.new);
