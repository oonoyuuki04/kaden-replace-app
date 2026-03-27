import 'package:flutter/material.dart';
import '../../../config/constants.dart';
import '../../../config/theme.dart';
import '../../../widgets/status_icon.dart';

/// HOME画面上部のサマリーカード（超過 / もうすぐ / OK）
class SummaryCards extends StatelessWidget {
  final int overdueCount;
  final int soonCount;
  final int okCount;
  final ValueChanged<ItemStatus>? onTap;

  const SummaryCards({
    super.key,
    required this.overdueCount,
    required this.soonCount,
    required this.okCount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryTile(
            status: ItemStatus.overdue,
            count: overdueCount,
            onTap: () => onTap?.call(ItemStatus.overdue),
          ),
        ),
        const SizedBox(width: AppConstants.spacingSm),
        Expanded(
          child: _SummaryTile(
            status: ItemStatus.soon,
            count: soonCount,
            onTap: () => onTap?.call(ItemStatus.soon),
          ),
        ),
        const SizedBox(width: AppConstants.spacingSm),
        Expanded(
          child: _SummaryTile(
            status: ItemStatus.ok,
            count: okCount,
            onTap: () => onTap?.call(ItemStatus.ok),
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final ItemStatus status;
  final int count;
  final VoidCallback? onTap;

  const _SummaryTile({
    required this.status,
    required this.count,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$_label：$count件',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: _color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppConstants.radiusCard),
            border: Border.all(color: _color.withValues(alpha: 0.3), width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StatusIcon(status: status, size: 24),
              const SizedBox(height: 4),
              Text(
                _label,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color get _color {
    switch (status) {
      case ItemStatus.overdue:
        return AppColors.statusDanger;
      case ItemStatus.soon:
        return AppColors.statusWarning;
      case ItemStatus.ok:
        return AppColors.statusSafe;
    }
  }

  String get _label {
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
