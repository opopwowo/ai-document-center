import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/util/text_format.dart';
import '../../documents/domain/entities/document.dart';
import '../../documents/presentation/documents_controller.dart';
import '../../scan/domain/image_capture_service.dart';
import '../../scan/presentation/scan_controller.dart';

/// 首頁：文件中心。
///
/// 憲章第 10 條：首頁永遠極簡 —— 直接呈現最近文件；主要動作「掃描」置於拇指可及處。
/// 有文件 → 縮圖卡片列表；無文件 → 乾淨空狀態引導。
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<Document>> docs =
        ref.watch(documentsControllerProvider);
    final bool isBusy =
        ref.watch(scanControllerProvider.select((s) => s.isBusy));

    // 擷取成功 → 導向預覽頁；擷取/處理階段出錯 → 於首頁提示（OCR 錯誤由預覽頁提示）。
    ref.listen<ScanState>(scanControllerProvider, (ScanState? prev, ScanState next) {
      if (prev?.phase != ScanPhase.captured &&
          next.phase == ScanPhase.captured) {
        context.push(AppRoutes.scanPreview);
      } else if (next.phase == ScanPhase.error &&
          (prev?.phase == ScanPhase.capturing ||
              prev?.phase == ScanPhase.processing) &&
          next.error != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.xl, AppSpacing.sm, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text('文件中心', style: theme.textTheme.headlineLarge),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.settings_outlined),
                      tooltip: '設定',
                    ),
                  ],
                ),
              ),
            ),
            docs.when(
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (Object e, _) => SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text('載入文件時發生問題：$e'),
                  ),
                ),
              ),
              data: (List<Document> items) => items.isEmpty
                  ? const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Center(child: _EmptyState()),
                      ),
                    )
                  : _DocumentGrid(items: items),
            ),
          ],
        ),
      ),
      // 主要動作：掃描（憲章：最顯眼、拇指可及）。
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isBusy ? null : () => _showCaptureSheet(context, ref),
        icon: isBusy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.document_scanner_outlined),
        label: Text(isBusy ? '開啟中…' : '掃描文件'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  /// 顯示「拍攝文件／從照片選擇／取消」選單。
  ///
  /// ★ iOS Safari 手勢關鍵：每個選項的 onTap 內「同步、不 await」呼叫
  /// [ScanController.startCapture]，使檔案選取器的 click() 落在該次點擊手勢內，
  /// iPhone 才會真的打開相機／相簿（原本 bug：await 選單後才擷取 → 手勢失效 → 沒反應）。
  void _showCaptureSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        void start(ImageCaptureSource source) {
          // 先同步啟動擷取（觸發 input.click()），再關閉選單。
          ref.read(scanControllerProvider.notifier).startCapture(source);
          Navigator.pop(sheetContext);
        }

        final ThemeData theme = Theme.of(sheetContext);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('掃描文件', style: theme.textTheme.titleLarge),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('拍攝文件'),
                onTap: () => start(ImageCaptureSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('從照片選擇'),
                onTap: () => start(ImageCaptureSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text('取消'),
                onTap: () => Navigator.pop(sheetContext),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.md),
                child: Text(
                  '首次使用會下載 OCR 語言模型，之後會更快。',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 文件縮圖卡片列表（Grid，隨寬度自動決定欄數）。
class _DocumentGrid extends StatelessWidget {
  const _DocumentGrid({required this.items});

  final List<Document> items;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final int columns = width >= 900 ? 4 : (width >= 600 ? 3 : 2);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl * 2),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 0.74,
        ),
        delegate: SliverChildBuilderDelegate(
          (BuildContext context, int index) =>
              _DocumentCard(document: items[index]),
          childCount: items.length,
        ),
      ),
    );
  }
}

/// 單一文件卡片：縮圖 + 名稱 + 建立時間。
class _DocumentCard extends ConsumerWidget {
  const _DocumentCard({required this.document});

  final Document document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<dynamic> thumb =
        ref.watch(thumbnailProvider(document.id));

    return Material(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.documentPath(document.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: thumb.maybeWhen(
                data: (dynamic bytes) => bytes == null
                    ? _thumbPlaceholder(theme)
                    : Image.memory(bytes, fit: BoxFit.cover),
                orElse: () => _thumbPlaceholder(theme),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    document.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    formatDateTime(document.createdAt),
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _thumbPlaceholder(ThemeData theme) => Container(
        color: theme.colorScheme.surfaceContainerHighest,
        child: Icon(Icons.image_outlined,
            color: theme.colorScheme.outline, size: 40),
      );
}

/// 空狀態：尚無文件時的乾淨引導。
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.description_outlined,
            size: 72, color: theme.colorScheme.outline),
        const SizedBox(height: AppSpacing.md),
        Text('還沒有文件', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '按下方「掃描文件」開始',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          '首次使用會下載 OCR 語言模型，之後會更快。',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
