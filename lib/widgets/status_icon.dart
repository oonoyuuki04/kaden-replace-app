import 'package:flutter/material.dart';
import '../config/theme.dart';

/// ステータス種別
enum ItemStatus { overdue, soon, ok }

/// ステータスの3重表現（色 + アイコン形状 + テキスト）
class StatusIcon extends StatelessWidget {
  final ItemStatus status;
  final double size;

  const StatusIcon({super.key, required this.status, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: _semanticsLabel,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: _color,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Icon(_icon, color: Colors.white, size: size * 0.55),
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

  /// アイコン形状で状態を区別（色覚多様性対応）
  IconData get _icon {
    switch (status) {
      case ItemStatus.overdue:
        return Icons.warning; // ⚠ 塗り三角
      case ItemStatus.soon:
        return Icons.change_history; // △ 線三角
      case ItemStatus.ok:
        return Icons.radio_button_unchecked; // ○ 丸線
    }
  }

  String get _semanticsLabel {
    switch (status) {
      case ItemStatus.overdue:
        return '期限超過';
      case ItemStatus.soon:
        return 'もうすぐ交換時期';
      case ItemStatus.ok:
        return '交換までまだ余裕あり';
    }
  }
}

/// ステータスのテキストラベル
class StatusLabel extends StatelessWidget {
  final ItemStatus status;

  const StatusLabel({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        _text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: status == ItemStatus.soon ? const Color(0xFF212121) : _color,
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

  String get _text {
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
