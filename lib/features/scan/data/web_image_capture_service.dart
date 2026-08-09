import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../domain/image_capture_service.dart';

/// Web 專用影像擷取（自製，取代 image_picker 的 web 實作）。
///
/// ★ 修復重點（iOS Safari「按了沒反應」的根因）★
/// iOS Safari 只有在**使用者手勢的同步呼叫堆疊內**觸發 `<input type=file>.click()`，
/// 才會打開相機/相簿；只要中間隔了 `await`（例如先 await 一個 bottom sheet 再擷取），
/// 手勢的「transient activation」就已失效，click() 會被瀏覽器**靜默忽略**→ 沒有任何反應。
///
/// 因此本實作刻意讓 [capture] 在回傳 Future *之前*，**同步**完成
/// 建立 input → 掛監聽 → `input.click()`；呼叫端只要在點擊事件處理中「不 await 就呼叫」它，
/// click() 便落在手勢堆疊內，iPhone 就能正常開啟相機/照片選擇。
class WebImageCaptureService implements ImageCaptureService {
  @override
  Future<CapturedImage?> capture(ImageCaptureSource source) {
    final Completer<CapturedImage?> completer = Completer<CapturedImage?>();

    // 建立隱藏（但仍在 DOM 內）的檔案輸入。iOS 需要 input 位於 DOM 才會觸發 change。
    final web.HTMLInputElement input =
        web.document.createElement('input') as web.HTMLInputElement;
    input
      ..type = 'file'
      ..accept = 'image/*';
    // 移到畫面外而非 display:none，最大化各版本 Safari 的相容性。
    input.style
      ..position = 'fixed'
      ..left = '-10000px'
      ..top = '0'
      ..opacity = '0'
      ..width = '1px'
      ..height = '1px';
    // 相機來源：capture=environment 提示使用後鏡頭拍攝；不支援時瀏覽器自動退回檔案選擇。
    if (source == ImageCaptureSource.camera) {
      input.setAttribute('capture', 'environment');
    }

    void cleanup() {
      // 監聽器隨元素移除一併釋放。
      input.remove();
    }

    // 選到檔案。
    input.addEventListener(
      'change',
      (web.Event _) {
        final web.FileList? files = input.files;
        if (files == null || files.length == 0) {
          if (!completer.isCompleted) completer.complete(null);
          cleanup();
          return;
        }
        final web.File file = files.item(0)!;
        // 讀取位元組（此時已在手勢之後，await 無妨）。
        file.arrayBuffer().toDart.then((JSArrayBuffer buffer) {
          if (!completer.isCompleted) {
            completer.complete(
              CapturedImage(
                bytes: buffer.toDart.asUint8List(),
                name: file.name.isEmpty ? 'scan.jpg' : file.name,
              ),
            );
          }
          cleanup();
        }).catchError((Object error) {
          if (!completer.isCompleted) completer.completeError(error);
          cleanup();
        });
      }.toJS,
    );

    // 使用者關閉選取器未選檔（Safari 16.4+/Chrome 113+ 會派送 cancel）。
    input.addEventListener(
      'cancel',
      (web.Event _) {
        if (!completer.isCompleted) completer.complete(null);
        cleanup();
      }.toJS,
    );

    web.document.body?.appendChild(input);

    // ★ 同步觸發 —— 必須落在使用者手勢堆疊內（呼叫端不可先 await）。
    input.click();

    return completer.future;
  }
}
