import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import 'scan_controller.dart';

/// 掃描預覽頁：顯示剛擷取的影像。
///
/// M1 後續會在此加入：AI 修圖（裁切/透視/增強）、色彩模式、OCR、儲存與分享。
class ScanPreviewPage extends ConsumerWidget {
  const ScanPreviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref.watch(scanControllerProvider.select((s) => s.imageBytes));
    return Scaffold(
      appBar: AppBar(title: const Text('預覽')),
      body: bytes == null
          ? const Center(child: Text('沒有影像'))
          : Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Image.memory(bytes, fit: BoxFit.contain),
                ),
              ),
            ),
    );
  }
}
