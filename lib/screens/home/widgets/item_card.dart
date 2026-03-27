import 'package:flutter/material.dart';
import '../../../config/constants.dart';
import '../../../config/theme.dart';
import '../../../widgets/status_icon.dart';

/// カテゴリからアイコンを取得
IconData _categoryIcon(String category) {
  switch (category) {
    case '浄水器':
      return Icons.water_drop_outlined;
    case 'エアコン':
      return Icons.ac_unit;
    case '掃除機':
      return Icons.cleaning_services_outlined;
    case '歯ブラシ':
      return Icons.brush_outlined;
    case 'プリンター':
      return Icons.print_outlined;
    default:
      return Icons.devices_other_outlined;
  }
}

/// HOME画面のアイテムカード（リデザイン版）
class ItemCard extends StatelessWidget {
  final String name;
  final String category;
  final String maker;
  final String? model;
  final ItemStatus status;
  final String remainingText;
  final int daysRemaining; // 残り日数（マイナス=超過）
  final int cycleDays; // 交換サイクル日数
  final DateTime nextReplaceAt;
  final VoidCallback? onTap;
  final VoidCallback? onBuyTap;

  const ItemCard({
    super.key,
    required this.name,
    required this.category,
    required this.maker,
    this.model,
    required this.status,
    required this.remainingText,
    required this.daysRemaining,
    required this.cycleDays,
    required this.nextReplaceAt,
    this.onTap,
    this.onBuyTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      label: '$name、$remainingText',
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppConstants.radiusCard),
              border: Border.all(
                color: _statusBorderColor,
                width: status == ItemStatus.overdue ? 1.5 : 1,
              ),
            ),
            child: Column(
              children: [
                // メインコンテンツ
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // カテゴリアイコン
                      _buildCategoryIcon(theme),
                      const SizedBox(width: 12),
                      // テキスト情報
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // アイテム名 + ステータスバッジ
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      height: 1.2,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _buildStatusChip(),
                              ],
                            ),
                            const SizedBox(height: 4),
                            // メーカー・型番
                            Text(
                              model != null ? '$maker · $model' : maker,
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.textTheme.bodySmall?.color
                                    ?.withValues(alpha: 0.7),
                                height: 1.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // プログレスバー + 日付セクション
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                  child: Column(
                    children: [
                      // プログレスバー
                      _buildProgressBar(theme),
                      const SizedBox(height: 8),
                      // 下段：残り日数 + 次回交換日 or 購入ボタン
                      Row(
                        children: [
                          // 残り日数テキスト
                          Text(
                            remainingText,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _statusColor,
                            ),
                          ),
                          const Spacer(),
                          if (status == ItemStatus.overdue && onBuyTap != null)
                            _buildBuyButton()
                          else
                            // 次回交換日
                            Text(
                              '次回 ${nextReplaceAt.month}/${nextReplaceAt.day}',
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.textTheme.bodySmall?.color
                                    ?.withValues(alpha: 0.5),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryIcon(ThemeData theme) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: _statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Icon(
          _categoryIcon(category),
          size: 22,
          color: _statusColor.withValues(alpha: 0.8),
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        _statusText,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: status == ItemStatus.soon
              ? const Color(0xFF7A6200)
              : _statusColor,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildProgressBar(ThemeData theme) {
    // 進捗率を計算（0.0〜1.0、超過時は1.0）
    final double progress;
    if (cycleDays <= 0) {
      progress = 1.0;
    } else if (daysRemaining <= 0) {
      progress = 1.0;
    } else {
      final elapsed = cycleDays - daysRemaining;
      progress = (elapsed / cycleDays).clamp(0.0, 1.0);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 5,
        child: LinearProgressIndicator(
          value: progress,
          backgroundColor: _statusColor.withValues(alpha: 0.08),
          valueColor: AlwaysStoppedAnimation<Color>(
            _statusColor.withValues(alpha: 0.6),
          ),
        ),
      ),
    );
  }

  Widget _buildBuyButton() {
    return SizedBox(
      height: 30,
      child: TextButton.icon(
        onPressed: onBuyTap,
        style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: AppColors.accent,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        icon: const Icon(Icons.shopping_cart_outlined, size: 14),
        label: const Text('購入'),
      ),
    );
  }

  Color get _statusColor {
    switch (status) {
      case ItemStatus.overdue:
        return AppColors.statusDanger;
      case ItemStatus.soon:
        return AppColors.statusWarning;
      case ItemStatus.ok:
        return AppColors.statusSafe;
    }
  }

  Color get _statusBorderColor {
    switch (status) {
      case ItemStatus.overdue:
        return AppColors.statusDanger.withValues(alpha: 0.4);
      case ItemStatus.soon:
        return AppColors.statusWarning.withValues(alpha: 0.3);
      case ItemStatus.ok:
        return const Color(0xFFE0E0E0);
    }
  }

  String get _statusText {
    switch (status) {
      case ItemStatus.overdue:
        return '超過';
      case ItemStatus.soon:
        return 'もうすぐ';
      case ItemStatus.ok:
        return 'OK';
    }
  }
}
