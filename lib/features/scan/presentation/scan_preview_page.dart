import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/util/text_format.dart';
import '../../documents/presentation/documents_controller.dart';
import '../domain/ocr_service.dart';
import 'scan_controller.dart';

/// 掃描預覽 + OCR 頁。
///
/// 流程（憲章第 5 條「拍照 → 等幾秒 → 完成」）：進入即自動 OCR → 顯示進度 →
/// 呈現可編輯文字 → 複製／重新辨識／儲存。原圖與 OCR 圖分離（憲章第 8 條）。
class ScanPreviewPage extends ConsumerStatefulWidget {
  const ScanPreviewPage({super.key});

  @override
  ConsumerState<ScanPreviewPage> createState() => _ScanPreviewPageState();
}

class _ScanPreviewPageState extends ConsumerState<ScanPreviewPage> {
  final TextEditingController _textController = TextEditingController();
  bool _seeded = false; // 是否已把 OCR 結果填入編輯框
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // 進入頁面即自動開始辨識（若已擷取但尚未辨識）。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ScanState st = ref.read(scanControllerProvider);
      if (st.phase == ScanPhase.captured) {
        ref.read(scanControllerProvider.notifier).runOcr();
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _reOcr() async {
    setState(() => _seeded = false);
    await ref.read(scanControllerProvider.notifier).runOcr();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _textController.text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('已複製文字')));
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final String text = _textController.text;
    final String derived = deriveTitleFromText(text);
    final String title = derived.isEmpty
        ? '掃描文件 ${formatDateTime(DateTime.now())}'
        : derived;
    try {
      await ref
          .read(scanControllerProvider.notifier)
          .save(title: title, text: text);
      await ref.read(documentsControllerProvider.notifier).refresh();
      ref.read(scanControllerProvider.notifier).reset();
      if (!mounted) return;
      context.go(AppRoutes.home);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('儲存失敗：$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ScanState st = ref.watch(scanControllerProvider);

    // OCR 完成時把結果填入可編輯框（僅第一次，避免覆蓋使用者編輯）。
    ref.listen<ScanState>(scanControllerProvider, (ScanState? prev, ScanState next) {
      if (next.phase == ScanPhase.done && !_seeded) {
        _textController.text = next.recognizedText ?? '';
        _seeded = true;
      }
    });

    final bool done = st.phase == ScanPhase.done;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (bool didPop, _) {
        if (didPop) ref.read(scanControllerProvider.notifier).reset();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('辨識結果'),
          actions: <Widget>[
            if (done) ...<Widget>[
              IconButton(
                tooltip: '重新辨識',
                onPressed: _reOcr,
                icon: const Icon(Icons.refresh),
              ),
              IconButton(
                tooltip: '複製文字',
                onPressed: _copy,
                icon: const Icon(Icons.copy_all_outlined),
              ),
            ],
          ],
        ),
        body: SafeArea(
          child: st.displayBytes == null
              ? const Center(child: Text('沒有影像'))
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: <Widget>[
                    // 原始（彩色）影像預覽。
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Image.memory(
                        st.displayBytes!,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _buildStatusSection(theme, st),
                  ],
                ),
        ),
        bottomNavigationBar: done ? _buildSaveBar(theme) : null,
      ),
    );
  }

  /// 依階段顯示：進度 / 可編輯結果 / 錯誤。
  Widget _buildStatusSection(ThemeData theme, ScanState st) {
    switch (st.phase) {
      case ScanPhase.ocrRunning:
      case ScanPhase.captured:
      case ScanPhase.processing:
      case ScanPhase.capturing:
        return _OcrProgressView(progress: st.progress);
      case ScanPhase.error:
        return _OcrErrorView(message: st.error ?? '辨識失敗', onRetry: _reOcr);
      case ScanPhase.done:
        return _buildResult(theme, st);
      case ScanPhase.idle:
        return const SizedBox.shrink();
    }
  }

  Widget _buildResult(ThemeData theme, ScanState st) {
    final double conf = st.confidence ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text('辨識文字', style: theme.textTheme.titleMedium),
            const Spacer(),
            _ConfidenceChip(confidence: conf),
          ],
        ),
        if (st.lowConfidence) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          _HintBanner(
            icon: Icons.info_outline,
            text: '文字可能不夠清楚（信心 ${conf.round()}%），建議重新拍攝或重新選擇圖片。',
            color: theme.colorScheme.tertiary,
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _textController,
          maxLines: null,
          minLines: 6,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            hintText: '（辨識結果，可直接編輯）',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '可直接編輯上方文字後再儲存。',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildSaveBar(ThemeData theme) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
      child: FilledButton.icon(
        onPressed: _saving ? null : _save,
        icon: _saving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.save_outlined),
        label: Text(_saving ? '儲存中…' : '儲存文件'),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
        ),
      ),
    );
  }
}

/// OCR 進度視圖：階段文字 + 進度條 + 百分比。
class _OcrProgressView extends StatelessWidget {
  const _OcrProgressView({required this.progress});

  final OcrProgress? progress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String stage = progress?.stage ?? '正在辨識文件…';
    final double? value = progress?.value;
    final String percent = value == null ? '' : '${(value * 100).round()}%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(stage, style: theme.textTheme.titleMedium)),
            if (percent.isNotEmpty)
              Text(percent, style: theme.textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 8,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '正在你的裝置上辨識，圖片不會上傳。首次使用需下載語言模型，請稍候。',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// OCR 錯誤視圖 + 重試。
class _OcrErrorView extends StatelessWidget {
  const _OcrErrorView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _HintBanner(
          icon: Icons.error_outline,
          text: message,
          color: theme.colorScheme.error,
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton.tonalIcon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('重新辨識'),
        ),
      ],
    );
  }
}

/// 信心值標籤。
class _ConfidenceChip extends StatelessWidget {
  const _ConfidenceChip({required this.confidence});

  final double confidence;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool low = confidence < 85;
    final Color color = low ? theme.colorScheme.tertiary : theme.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        '信心 ${confidence.round()}%',
        style: theme.textTheme.labelLarge?.copyWith(color: color),
      ),
    );
  }
}

/// 提示橫幅（資訊／錯誤共用）。
class _HintBanner extends StatelessWidget {
  const _HintBanner({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: color, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(text, style: theme.textTheme.bodyLarge?.copyWith(color: color)),
          ),
        ],
      ),
    );
  }
}
