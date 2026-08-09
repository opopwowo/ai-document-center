import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../domain/document_repository.dart';
import '../domain/entities/document.dart';

/// 以 Hive CE 實作的文件庫儲存。
///
/// 憲章決策 D4／task 九、十：**裝置端優先、離線可用**。
/// - Web：Hive 底層使用 **IndexedDB**（非 localStorage），可安心存大張影像位元組；
///   使用者關閉/重開瀏覽器後文件仍在，且離線也能瀏覽已存文件。
/// - metadata 存 [_docBoxName]（每份文件一筆 JSON Map，key＝文件 id）。
/// - 影像位元組存 [_imgBoxName]（原圖與縮圖各一筆 Uint8List）。
class HiveDocumentRepository implements DocumentRepository {
  static const String _docBoxName = 'documents';
  static const String _imgBoxName = 'doc_images';

  late final Box<dynamic> _docBox;
  late final Box<dynamic> _imgBox;
  bool _initialized = false;

  static String _origKey(String id) => 'orig:$id';
  static String _thumbKey(String id) => 'thumb:$id';

  @override
  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    _docBox = await Hive.openBox<dynamic>(_docBoxName);
    _imgBox = await Hive.openBox<dynamic>(_imgBoxName);
    _initialized = true;
  }

  @override
  Future<List<Document>> getAll() async {
    final List<Document> docs = _docBox.values
        .map((dynamic v) => Document.fromJson(_asStringMap(v)))
        .toList();
    // 憲章第 10 條：呈現「最近使用」→ 新到舊。
    docs.sort((Document a, Document b) => b.createdAt.compareTo(a.createdAt));
    return docs;
  }

  @override
  Future<Document?> getById(String id) async {
    final dynamic raw = _docBox.get(id);
    if (raw == null) return null;
    return Document.fromJson(_asStringMap(raw));
  }

  @override
  Future<void> save(
    Document document, {
    required Uint8List originalBytes,
    required Uint8List thumbnailBytes,
  }) async {
    await _imgBox.put(_origKey(document.id), originalBytes);
    await _imgBox.put(_thumbKey(document.id), thumbnailBytes);
    await _docBox.put(document.id, document.toJson());
  }

  @override
  Future<void> update(Document document) async {
    await _docBox.put(document.id, document.toJson());
  }

  @override
  Future<Uint8List?> loadOriginal(String id) => _readBytes(_origKey(id));

  @override
  Future<Uint8List?> loadThumbnail(String id) => _readBytes(_thumbKey(id));

  @override
  Future<void> delete(String id) async {
    await _imgBox.delete(_origKey(id));
    await _imgBox.delete(_thumbKey(id));
    await _docBox.delete(id);
  }

  Future<Uint8List?> _readBytes(String key) async {
    final dynamic raw = _imgBox.get(key);
    if (raw == null) return null;
    // Hive 可能回傳 List<int>；統一轉為 Uint8List 供 Image.memory 使用。
    return raw is Uint8List ? raw : Uint8List.fromList((raw as List).cast<int>());
  }

  /// Hive 讀回的 Map 可能是 `Map<dynamic,dynamic>`；轉為 `Map<String,dynamic>`。
  Map<String, dynamic> _asStringMap(dynamic raw) =>
      Map<String, dynamic>.from(raw as Map);
}

/// 文件庫儲存的 DI 提供者。
///
/// 於 `main()` 完成 [DocumentRepository.init] 後以 `overrideWithValue` 注入實例，
/// 確保 UI 首次讀取前 box 已開啟。
final documentRepositoryProvider = Provider<DocumentRepository>(
  (ref) => throw UnimplementedError('documentRepositoryProvider 必須於 main() 覆寫注入'),
);
