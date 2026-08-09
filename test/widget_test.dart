import 'dart:typed_data';

import 'package:docscan/app/app.dart';
import 'package:docscan/features/documents/domain/document_repository.dart';
import 'package:docscan/features/documents/domain/entities/document.dart';
import 'package:docscan/features/documents/data/hive_document_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 測試用的記憶體儲存（取代 web 的 IndexedDB／Hive，讓 widget test 可跑）。
class InMemoryDocumentRepository implements DocumentRepository {
  final Map<String, Document> _docs = <String, Document>{};
  final Map<String, Uint8List> _orig = <String, Uint8List>{};
  final Map<String, Uint8List> _thumb = <String, Uint8List>{};

  @override
  Future<void> init() async {}

  @override
  Future<List<Document>> getAll() async {
    final List<Document> list = _docs.values.toList();
    list.sort((Document a, Document b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<Document?> getById(String id) async => _docs[id];

  @override
  Future<void> save(
    Document document, {
    required Uint8List originalBytes,
    required Uint8List thumbnailBytes,
  }) async {
    _docs[document.id] = document;
    _orig[document.id] = originalBytes;
    _thumb[document.id] = thumbnailBytes;
  }

  @override
  Future<void> update(Document document) async => _docs[document.id] = document;

  @override
  Future<Uint8List?> loadOriginal(String id) async => _orig[id];

  @override
  Future<Uint8List?> loadThumbnail(String id) async => _thumb[id];

  @override
  Future<void> delete(String id) async {
    _docs.remove(id);
    _orig.remove(id);
    _thumb.remove(id);
  }
}

void main() {
  testWidgets('首頁顯示標題、主要動作按鈕與空狀態', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          documentRepositoryProvider
              .overrideWithValue(InMemoryDocumentRepository()),
        ],
        child: const DocScanApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 憲章：首頁極簡，主要動作「掃描」須明確可見。
    expect(find.text('文件中心'), findsOneWidget);
    expect(find.text('掃描文件'), findsOneWidget);
    // 無文件時顯示空狀態引導。
    expect(find.text('還沒有文件'), findsOneWidget);
  });
}
