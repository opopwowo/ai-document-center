import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'features/documents/data/hive_document_repository.dart';
import 'features/documents/domain/document_repository.dart';

/// 進入點。
///
/// 先完成本機儲存（Hive／web 為 IndexedDB）初始化，再以 `overrideWithValue`
/// 將已開啟 box 的 repository 注入 Riverpod，確保首頁首次讀取前資料層已就緒。
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final DocumentRepository repository = HiveDocumentRepository();
  await repository.init();

  runApp(
    ProviderScope(
      overrides: <Override>[
        documentRepositoryProvider.overrideWithValue(repository),
      ],
      child: const DocScanApp(),
    ),
  );
}
