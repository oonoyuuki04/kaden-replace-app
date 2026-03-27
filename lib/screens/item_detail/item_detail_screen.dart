import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../models/item.dart';
import '../../models/replacement_history.dart';
import '../../providers/auth_provider.dart';
import '../../providers/item_provider.dart';
import '../../widgets/status_icon.dart';
import '../../widgets/pr_label.dart';

/// アイテム詳細用プロバイダー
final _itemProvider =
    StreamProvider.family<Item?, String>((ref, itemId) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref
      .watch(itemRepositoryProvider)
      .watchItems(uid)
      .map((items) {
    try {
      return items.firstWhere((i) => i.id == itemId);
    } catch (_) {
      return null;
    }
  });
});

final _historyProvider =
    StreamProvider.family<List<ReplacementHistory>, String>((ref, itemId) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.watch(itemRepositoryProvider).watchHistory(uid, itemId);
});

class ItemDetailScreen extends ConsumerWidget {
  final String itemId;

  const ItemDetailScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemAsync = ref.watch(_itemProvider(itemId));

    return itemAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('読み込みに失敗しました')),
      ),
      data: (item) {
        if (item == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('アイテムが見つかりません')),
          );
        }

        final status = getItemStatus(item);
        final remaining = getRemainingText(item);

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
            title: Text(
              item.consumableName ?? item.categoryName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, ref),
                tooltip: '削除',
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            children: [
              _buildStatusCard(context, ref, item, status, remaining),
              const SizedBox(height: AppConstants.spacingLg),
              _buildSectionTitle('製品情報'),
              const SizedBox(height: AppConstants.spacingSm),
              _buildInfoCard(context, item),
              const SizedBox(height: AppConstants.spacingLg),
              _buildSectionTitle('おすすめの購入先'),
              const SizedBox(height: AppConstants.spacingSm),
              _buildProductCard(context),
              const SizedBox(height: AppConstants.spacingLg),
              _buildSectionTitle('価格推移'),
              const SizedBox(height: AppConstants.spacingSm),
              _buildPriceHistoryLocked(context),
              const SizedBox(height: AppConstants.spacingLg),
              _buildSectionTitle('交換履歴'),
              const SizedBox(height: AppConstants.spacingSm),
              _buildHistoryList(context, ref),
              const SizedBox(height: AppConstants.spacingXxl),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Color(0xFF757575),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, WidgetRef ref, Item item,
      ItemStatus status, String remaining) {
    final statusColor = switch (status) {
      ItemStatus.overdue => AppColors.statusDanger,
      ItemStatus.soon => AppColors.statusWarning,
      ItemStatus.ok => AppColors.statusSafe,
    };

    final days = item.nextReplaceAt.difference(DateTime.now()).inDays;
    final statusMessage = switch (status) {
      ItemStatus.overdue => '交換時期を${-days}日過ぎています',
      ItemStatus.soon => 'あと$days日で交換時期です',
      ItemStatus.ok => '交換までまだ余裕があります',
    };

    final nextDate =
        '${item.nextReplaceAt.year}/${item.nextReplaceAt.month.toString().padLeft(2, '0')}/${item.nextReplaceAt.day.toString().padLeft(2, '0')}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusIcon(status: status, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        statusMessage,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '次回交換: $nextDate',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _replaceItem(context, ref),
                icon: const Icon(Icons.check_circle),
                label: const Text('交換済みにする'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, Item item) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        child: Column(
          children: [
            _buildInfoRow(context, 'カテゴリ', item.categoryName),
            const Divider(height: 24),
            _buildInfoRow(context, 'メーカー', item.makerName),
            if (item.productName != null) ...[
              const Divider(height: 24),
              _buildInfoRow(context, 'モデル', item.productName!),
            ],
            const Divider(height: 24),
            _buildInfoRow(
                context, '交換サイクル', '${item.cycleValue}${item.cycleUnit.label}'),
            const Divider(height: 24),
            _buildInfoRow(context, '交換回数', '${item.replacementCount}回'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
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
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(BuildContext context) {
    // TODO: Firestoreの商品キャッシュから取得
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const PrLabel(),
                const Spacer(),
                Text(
                  '準備中',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Column(
                children: [
                  Icon(Icons.shopping_bag_outlined,
                      size: 40, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text(
                    '商品情報は近日公開',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceHistoryLocked(BuildContext context) {
    return Card(
      child: Container(
        height: 120,
        width: double.infinity,
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0.1,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildBar(0.4),
                    _buildBar(0.6),
                    _buildBar(0.5),
                    _buildBar(0.8),
                    _buildBar(0.7),
                    _buildBar(0.3),
                    _buildBar(0.9),
                  ],
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock, color: Color(0xFF9E9E9E), size: 28),
                  const SizedBox(height: 4),
                  Text(
                    'プレミアムで解放',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBar(double heightFactor) {
    return Expanded(
      child: FractionallySizedBox(
        heightFactor: heightFactor,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: const BoxDecoration(
            color: AppColors.statusSafe,
            borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryList(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(_historyProvider(itemId));

    return historyAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(AppConstants.spacingMd),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (_, _) => const Card(
        child: Padding(
          padding: EdgeInsets.all(AppConstants.spacingMd),
          child: Text('履歴の取得に失敗しました'),
        ),
      ),
      data: (histories) {
        if (histories.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingMd),
              child: Center(
                child: Text(
                  '交換履歴はまだありません',
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ),
            ),
          );
        }

        return Card(
          child: Column(
            children: histories.asMap().entries.map((entry) {
              final history = entry.value;
              final isLast = entry.key == histories.length - 1;
              final date =
                  '${history.replacedAt.year}/${history.replacedAt.month.toString().padLeft(2, '0')}/${history.replacedAt.day.toString().padLeft(2, '0')}';

              return Column(
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      radius: 18,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.1),
                      child: Icon(
                        Icons.history,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    title:
                        Text(date, style: const TextStyle(fontSize: 14)),
                    subtitle: Text(
                      '${history.usageDays}日使用',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF757575)),
                    ),
                  ),
                  if (!isLast) const Divider(height: 1, indent: 56),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Future<void> _replaceItem(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('交換済みにする'),
        content: const Text('このアイテムを交換済みとして記録しますか？\n次回の交換予定日が再計算されます。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('交換済み'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    try {
      await ref.read(itemRepositoryProvider).replaceItem(uid, itemId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('交換を記録しました')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: $e')),
        );
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('アイテム削除'),
        content: const Text('このアイテムを削除しますか？\nこの操作は取り消せません。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusDanger,
              foregroundColor: Colors.white,
            ),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    try {
      await ref.read(itemRepositoryProvider).deleteItem(uid, itemId);
      if (context.mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('アイテムを削除しました')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('削除に失敗しました: $e')),
        );
      }
    }
  }
}
