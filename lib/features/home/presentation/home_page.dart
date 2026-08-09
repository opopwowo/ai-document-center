import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../scan/domain/image_capture_service.dart';
import '../../scan/presentation/scan_controller.dart';

/// 首頁。
///
/// 憲章：首頁「永遠極簡」，主要功能不超過 5 個，直接呈現最近／待整理／收藏，
/// 讓使用者不用找資料夾；主要動作「掃描」置於拇指可及處。
/// M1：空狀態 + 掃描擷取（拍照／相簿）→ 預覽；歷史與其餘功能於後續步驟串接。
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final bool isCapturing =
        ref.watch(scanControllerProvider.select((s) => s.isCapturing));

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
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Center(child: _EmptyState()),
              ),
            ),
          ],
        ),
      ),
      // 主要動作：掃描（憲章：最顯眼、拇指可及）。
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isCapturing ? null : () => _startScan(context, ref),
        icon: isCapturing
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.document_scanner_outlined),
        label: Text(isCapturing ? '開啟中…' : '掃描文件'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  /// 啟動掃描：先問來源（拍照／相簿），擷取成功後導向預覽頁。
  Future<void> _startScan(BuildContext context, WidgetRef ref) async {
    final ImageCaptureSource? source = await showModalBottomSheet<ImageCaptureSource>(
      context: context,
      showDragHandle: true,
      builder: (_) => const _CaptureSourceSheet(),
    );
    if (source == null) return;

    final bool ok = await ref.read(scanControllerProvider.notifier).capture(source);
    if (!context.mounted) return;
    if (ok) {
      context.push(AppRoutes.scanPreview);
    } else {
      final String? error = ref.read(scanControllerProvider).error;
      if (error != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('擷取失敗：$error')));
      }
    }
  }
}

/// 掃描來源選擇（拍照／相簿）。
class _CaptureSourceSheet extends StatelessWidget {
  const _CaptureSourceSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('拍照'),
            onTap: () => Navigator.pop(context, ImageCaptureSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('從相簿選擇'),
            onTap: () => Navigator.pop(context, ImageCaptureSource.gallery),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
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
        Icon(Icons.description_outlined, size: 72, color: theme.colorScheme.outline),
        const SizedBox(height: AppSpacing.md),
        Text('還沒有文件', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '按下方「掃描文件」開始',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
