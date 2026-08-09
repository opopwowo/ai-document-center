import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/hive_document_repository.dart';
import '../domain/entities/document.dart';

/// 文件庫列表控制器：載入全部文件並支援刪除/重整（手寫 AsyncNotifier）。
class DocumentsController extends AsyncNotifier<List<Document>> {
  @override
  Future<List<Document>> build() async {
    return ref.read(documentRepositoryProvider).getAll();
  }

  /// 重新載入（儲存/刪除後呼叫，讓首頁即時反映）。
  Future<void> refresh() async {
    state = const AsyncLoading<List<Document>>();
    state = await AsyncValue.guard(
      () => ref.read(documentRepositoryProvider).getAll(),
    );
  }

  /// 刪除一份文件並重整列表。
  Future<void> delete(String id) async {
    await ref.read(documentRepositoryProvider).delete(id);
    await refresh();
  }
}

final documentsControllerProvider =
    AsyncNotifierProvider<DocumentsController, List<Document>>(
  DocumentsController.new,
);

/// 單一文件 metadata（詳情頁用）。key＝文件 id。
final documentProvider = FutureProvider.family<Document?, String>(
  (ref, String id) {
    // 依賴列表控制器：儲存/刪除後 refresh 會連帶讓詳情資料重讀。
    ref.watch(documentsControllerProvider);
    return ref.read(documentRepositoryProvider).getById(id);
  },
);

/// 縮圖位元組（列表卡片用）。key＝文件 id。
final thumbnailProvider = FutureProvider.family<Uint8List?, String>(
  (ref, String id) => ref.read(documentRepositoryProvider).loadThumbnail(id),
);

/// 原圖位元組（詳情頁用）。key＝文件 id。
final originalImageProvider = FutureProvider.family<Uint8List?, String>(
  (ref, String id) => ref.read(documentRepositoryProvider).loadOriginal(id),
);
