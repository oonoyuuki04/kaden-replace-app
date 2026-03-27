import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/constants.dart';
import '../../providers/item_provider.dart';
import '../../widgets/empty_state.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(itemsStreamProvider);
    final counts = ref.watch(itemCountsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'みんなの統計',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const EmptyState(
          icon: Icons.bar_chart,
          title: 'データの取得に失敗しました',
          description: '再度お試しください',
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.bar_chart,
              title: 'まだ統計データがありません',
              description: 'アイテムを登録すると\nあなたの交換状況が表示されます',
            );
          }

          return ListView(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            children: [
              // あなたの状況
              const Text(
                'あなたの交換状況',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF757575),
                ),
              ),
              const SizedBox(height: AppConstants.spacingSm),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingMd),
                  child: Column(
                    children: [
                      _buildStatRow(context, '登録アイテム数',
                          '${items.length}件'),
                      const Divider(height: 24),
                      _buildStatRow(context, '交換超過',
                          '${counts.overdue}件',
                          valueColor: counts.overdue > 0
                              ? const Color(0xFFD32F2F)
                              : null),
                      const Divider(height: 24),
                      _buildStatRow(context, 'もうすぐ交換',
                          '${counts.soon}件',
                          valueColor: counts.soon > 0
                              ? const Color(0xFFF9A825)
                              : null),
                      const Divider(height: 24),
                      _buildStatRow(context, '正常', '${counts.ok}件',
                          valueColor: const Color(0xFF388E3C)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),

              // みんなの統計（プレースホルダー）
              const Text(
                'みんなの交換周期',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF757575),
                ),
              ),
              const SizedBox(height: AppConstants.spacingSm),
              Card(
                child: Container(
                  height: 120,
                  padding: const EdgeInsets.all(AppConstants.spacingMd),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lock,
                            color: Color(0xFF9E9E9E), size: 28),
                        const SizedBox(height: 4),
                        Text(
                          'データが集まると表示されます',
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXxl),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatRow(BuildContext context, String label, String value,
      {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
