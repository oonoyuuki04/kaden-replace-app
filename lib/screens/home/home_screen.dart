import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/constants.dart';
import '../../providers/item_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/status_icon.dart';
import 'widgets/summary_card.dart';
import 'widgets/item_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'カエドキ',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: 通知画面
            },
            tooltip: '通知',
          ),
        ],
      ),
      body: _buildBody(context, ref),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(itemsStreamProvider);
    final counts = ref.watch(itemCountsProvider);

    return itemsAsync.when(
      loading: () => const LoadingShimmer(),
      error: (error, _) => ErrorView(
        message: 'データの取得に失敗しました',
        onRetry: () => ref.invalidate(itemsStreamProvider),
      ),
      data: (items) {
        if (items.isEmpty) {
          return ListView(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            children: [
              SummaryCards(
                overdueCount: 0,
                soonCount: 0,
                okCount: 0,
              ),
              const SizedBox(height: AppConstants.spacingXxl),
              const EmptyState(
                icon: Icons.add_circle_outline,
                title: 'アイテムがありません',
                description: '右下の＋ボタンから\n交換管理したいアイテムを登録しましょう',
              ),
            ],
          );
        }

        return ListView(
          padding: const EdgeInsets.all(AppConstants.spacingMd),
          children: [
            // サマリーカード
            SummaryCards(
              overdueCount: counts.overdue,
              soonCount: counts.soon,
              okCount: counts.ok,
            ),
            const SizedBox(height: AppConstants.spacingLg),

            // セクションタイトル
            const Text(
              'アイテムリスト',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF757575),
              ),
            ),
            const SizedBox(height: AppConstants.spacingSm),

            // アイテムカード
            ...items.map((item) {
              final status = getItemStatus(item);
              final remaining = getRemainingText(item);
              final daysRemaining =
                  item.nextReplaceAt.difference(DateTime.now()).inDays;
              return Padding(
                padding:
                    const EdgeInsets.only(bottom: AppConstants.spacingSm),
                child: ItemCard(
                  name: item.consumableName ?? item.categoryName,
                  category: item.categoryName,
                  maker: item.makerName,
                  model: item.productName,
                  status: status,
                  remainingText: remaining,
                  daysRemaining: daysRemaining,
                  cycleDays: item.cycleDays,
                  nextReplaceAt: item.nextReplaceAt,
                  onTap: () => context.push('/item/${item.id}'),
                  onBuyTap: status == ItemStatus.overdue
                      ? () {
                          // TODO: 商品検索画面へ
                        }
                      : null,
                ),
              );
            }),

            // 下部余白（BottomNav + 広告分）
            const SizedBox(height: AppConstants.spacingXxl),
          ],
        );
      },
    );
  }
}
