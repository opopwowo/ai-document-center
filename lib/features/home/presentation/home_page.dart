import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';

/// 首頁。
///
/// 憲章：首頁「永遠極簡」，主要功能不超過 5 個，直接呈現最近／待整理／收藏，
/// 讓使用者不用找資料夾；主要動作「掃描」置於拇指可及處。
/// M1：先建立乾淨骨架與空狀態；掃描與歷史於後續步驟串接。
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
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
        onPressed: () {},
        icon: const Icon(Icons.document_scanner_outlined),
        label: const Text('掃描文件'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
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
