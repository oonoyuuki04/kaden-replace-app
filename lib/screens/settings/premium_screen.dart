import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';

class PremiumScreen extends ConsumerWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(appUserProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('プレミアム',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('エラー: $e')),
        data: (user) {
          final isPremium = user?.isPremium ?? false;

          return ListView(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            children: [
              // 現在のプラン表示
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isPremium
                      ? theme.colorScheme.primary.withValues(alpha: 0.08)
                      : const Color(0xFFF5F5F5),
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusCard),
                  border: Border.all(
                    color: isPremium
                        ? theme.colorScheme.primary.withValues(alpha: 0.3)
                        : const Color(0xFFE0E0E0),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      isPremium ? Icons.workspace_premium : Icons.star_outline,
                      size: 48,
                      color: isPremium
                          ? theme.colorScheme.primary
                          : const Color(0xFF9E9E9E),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isPremium ? 'プレミアムプラン' : '無料プラン',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isPremium
                            ? theme.colorScheme.primary
                            : null,
                      ),
                    ),
                    if (isPremium && user?.premiumExpiresAt != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '有効期限: ${user!.premiumExpiresAt!.year}/${user.premiumExpiresAt!.month}/${user.premiumExpiresAt!.day}',
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFF757575)),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),

              // 機能比較
              const Text(
                'プラン比較',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildCompareCard(context, [
                _CompareRow(
                    '登録アイテム数', '${AppConstants.freeItemLimit}件まで', '無制限'),
                _CompareRow('リマインダー通知', 'あり', 'あり'),
                _CompareRow('広告', 'あり', '非表示'),
                _CompareRow('データエクスポート', '-', 'あり'),
                _CompareRow('家族共有', '-', 'あり'),
                _CompareRow('カスタム通知', '-', 'あり'),
              ]),
              const SizedBox(height: AppConstants.spacingLg),

              if (!isPremium) ...[
                // アップグレードボタン
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // TODO: RevenueCat購入フロー
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('プレミアムプランは今後提供予定です')),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'プレミアムにアップグレード',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    '月額480円 / 年額3,800円',
                    style: TextStyle(fontSize: 13, color: Color(0xFF757575)),
                  ),
                ),
              ],
              const SizedBox(height: AppConstants.spacingLg),

              // 復元ボタン
              Center(
                child: TextButton(
                  onPressed: () {
                    // TODO: RevenueCat復元
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('購入の復元処理は今後対応予定です')),
                    );
                  },
                  child: const Text(
                    '以前の購入を復元',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCompareCard(BuildContext context, List<_CompareRow> rows) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          // ヘッダー
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF5F5F5),
              borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppConstants.radiusCard)),
            ),
            child: const Row(
              children: [
                Expanded(
                    flex: 3,
                    child: Text('機能',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF757575)))),
                Expanded(
                    flex: 2,
                    child: Text('無料',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF757575)))),
                Expanded(
                    flex: 2,
                    child: Text('プレミアム',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF388E3C)))),
              ],
            ),
          ),
          ...rows.map((row) => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(
                      top: BorderSide(color: Color(0xFFEEEEEE), width: 1)),
                ),
                child: Row(
                  children: [
                    Expanded(
                        flex: 3,
                        child: Text(row.feature,
                            style: const TextStyle(fontSize: 13))),
                    Expanded(
                      flex: 2,
                      child: Text(
                        row.free,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: row.free == '-'
                              ? const Color(0xFFBDBDBD)
                              : null,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        row.premium,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF388E3C),
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _CompareRow {
  final String feature;
  final String free;
  final String premium;
  const _CompareRow(this.feature, this.free, this.premium);
}
