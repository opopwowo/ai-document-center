import 'dart:typed_data';

import 'entities/document.dart';

/// 文件庫儲存介面（Repository Pattern：隔離儲存細節）。
///
/// 憲章決策 D4／task 九、十：**裝置端優先、離線可用**。
/// Web 實作以 Hive CE（底層為 IndexedDB）保存 metadata 與影像位元組，
/// 使用者關閉分頁/瀏覽器後重開，文件仍在。
///
/// 影像不放進 [Document]（避免大位元組進入 domain model），改由本介面
/// 依邏輯 key 讀寫；[Document.originalImagePath] 即該影像的邏輯 key。
abstract interface class DocumentRepository {
  /// 初始化底層儲存（開 box）。App 啟動時呼叫一次。
  Future<void> init();

  /// 取回全部文件（依建立時間新→舊）。
  Future<List<Document>> getAll();

  /// 依 id 取單一文件。
  Future<Document?> getById(String id);

  /// 新增或覆寫一份文件（含原圖與縮圖位元組）。
  Future<void> save(
    Document document, {
    required Uint8List originalBytes,
    required Uint8List thumbnailBytes,
  });

  /// 只更新 metadata（例如編輯後的 OCR 文字、標題），不動影像。
  Future<void> update(Document document);

  /// 讀取原圖位元組（詳情頁顯示用）。
  Future<Uint8List?> loadOriginal(String id);

  /// 讀取縮圖位元組（列表用，省記憶體）。
  Future<Uint8List?> loadThumbnail(String id);

  /// 刪除文件與其所有影像。
  Future<void> delete(String id);
}
