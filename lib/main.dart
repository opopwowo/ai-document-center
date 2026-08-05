import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

/// 進入點。`ProviderScope` 啟用 Riverpod 相依注入。
void main() {
  runApp(const ProviderScope(child: DocScanApp()));
}
