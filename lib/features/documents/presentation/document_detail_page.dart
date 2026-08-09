import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/util/text_format.dart';
import '../../scan/data/default_image_processor.dart';
import '../../scan/data/ocr_service_factory.dart';
import '../../scan/domain/ocr_service.dart';
import '../data/hive_document_repository.dart';
import '../domain/entities/document.dart';
import 'documents_controller.dart';

/// 文件詳情頁：查看原圖 + OCR 文字，可編輯／複製／重新辨識／儲存／刪除。
///
/// task 八：點擊列表即回到此頁再次查看；關閉重開仍在（資料存 IndexedDB）。
class DocumentDetailPage extends ConsumerStatefulWidget {
  const DocumentDetailPage({super.key, required this.documentId});

  final String documentId;

  @override
  ConsumerState<DocumentDetailPage> createState() => _DocumentDetailPageState();
}

class _DocumentDetailPageState extends ConsumerState<DocumentDetailPage> {
  final TextEditingController _textController = TextEditingController();
  bool _seeded = false;
  bool _dirty = false; // 文字是否被修改（決定「儲存」是否可用）
  bool _saving = false;

  // 重新辨識的本機進度狀態。
  bool _ocrRunning = false;
  OcrProgress? _ocrProgress;

  @override
  void initState() {
    super.initState();
    _textController.addListener(() {
      if (!_dirty) setState(() => _dirty = true);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _textController.text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('已複製文字')));
  }

  Future<void> _save(Document doc) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final Document updated = doc.copyWith(
        ocrText: _textController.text,
        updatedAt: DateTime.now(),
      );
      await ref.read(documentRepositoryProvider).update(updated);
      await ref.read(documentsControllerProvider.notifier).refresh();
      if (!mounted) return;
      setState(() {
        _saving = false;
        _dirty = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('已儲存')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('儲存失敗：$e')));
    }
  }

  /// 重新辨識：以儲存的原圖重新做影像最佳化 + OCR。
  Future<void> _reOcr() async {
    final OcrService ocr = ref.read(ocrServiceProvider);
    if (!ocr.isSupported) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('此平台的文字辨識尚未支援。')),
      );
      return;
    }
    final Uint8List? original =
        await ref.read(originalImageProvider(widget.documentId).future);
    if (original == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('找不到原始影像，無法重新辨識。')),
      );
      return;
    }
    setState(() {
      _ocrRunning = true;
      _ocrProgress = const OcrProgress('準備辨識…', null);
    });
    try {
      final processed =
          await ref.read(imageProcessorProvider).process(original);
      final OcrResult result = await ocr.recognize(
        processed.ocrBytes,
        onProgress: (OcrProgress p) {
          if (mounted && _ocrRunning) setState(() => _ocrProgress = p);
        },
      );
      if (!mounted) return;
      setState(() {
        _textController.text = result.text;
        _dirty = true;
        _ocrRunning = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已重新辨識（信心 ${result.confidence.round()}%）')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _ocrRunning = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('這張圖片文字不夠清楚，可以重新拍攝或重新選擇圖片。')),
      );
    }
  }

  Future<void> _delete() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('刪除文件'),
        content: const Text('確定要刪除這份文件嗎？此動作無法復原。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('刪除'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref
        .read(documentsControllerProvider.notifier)
        .delete(widget.documentId);
    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<Document?> docAsync =
        ref.watch(documentProvider(widget.documentId));

    return docAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (Object e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('載入失敗：$e')),
      ),
      data: (Document? doc) {
        if (doc == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('找不到這份文件')),
          );
        }
        // 首次載入把已存文字填入編輯框。
        if (!_seeded) {
          _textController.text = doc.ocrText ?? '';
          _seeded = true;
          _dirty = false;
        }
        return _buildContent(theme, doc);
      },
    );
  }

  Widget _buildContent(ThemeData theme, Document doc) {
    final AsyncValue<Uint8List?> imageAsync =
        ref.watch(originalImageProvider(doc.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(doc.title, overflow: TextOverflow.ellipsis),
        actions: <Widget>[
          IconButton(
            tooltip: '重新辨識',
            onPressed: _ocrRunning ? null : _reOcr,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: '複製文字',
            onPressed: _copy,
            icon: const Icon(Icons.copy_all_outlined),
          ),
          IconButton(
            tooltip: '刪除',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: <Widget>[
            imageAsync.maybeWhen(
              data: (Uint8List? bytes) => bytes == null
                  ? const SizedBox.shrink()
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Image.memory(bytes, fit: BoxFit.contain),
                    ),
              orElse: () => const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('建立於 ${formatDateTime(doc.createdAt)}',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.lg),
            if (_ocrRunning) ...<Widget>[
              _InlineOcrProgress(progress: _ocrProgress),
              const SizedBox(height: AppSpacing.lg),
            ],
            Text('辨識文字', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _textController,
              maxLines: null,
              minLines: 6,
              keyboardType: TextInputType.multiline,
              decoration: InputDecoration(
                hintText: '（此文件尚無文字，可重新辨識或直接輸入）',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
        child: FilledButton.icon(
          onPressed: (_dirty && !_saving) ? () => _save(doc) : null,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_outlined),
          label: Text(_saving ? '儲存中…' : '儲存變更'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
      ),
    );
  }
}

/// 詳情頁重新辨識時的行內進度。
class _InlineOcrProgress extends StatelessWidget {
  const _InlineOcrProgress({required this.progress});

  final OcrProgress? progress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String stage = progress?.stage ?? '正在辨識文字…';
    final double? value = progress?.value;
    final String percent = value == null ? '' : '${(value * 100).round()}%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(stage, style: theme.textTheme.titleMedium)),
            if (percent.isNotEmpty) Text(percent),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(value: value, minHeight: 8),
        ),
      ],
    );
  }
}
