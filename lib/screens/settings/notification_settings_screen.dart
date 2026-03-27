import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/constants.dart';
import '../../services/notification_service.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  bool _enabled = true;
  bool _onDay = true;
  bool _oneDayBefore = false;
  bool _threeDaysBefore = true;
  bool _oneWeekBefore = true;
  TimeOfDay _notifyTime = const TimeOfDay(hour: 9, minute: 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('通知設定',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        children: [
          // 通知の有効/無効
          SwitchListTile(
            title: const Text('通知を有効にする'),
            subtitle: const Text('交換時期のリマインダーを受け取ります'),
            value: _enabled,
            activeTrackColor: theme.colorScheme.primary,
            onChanged: (v) async {
              if (v) {
                final granted =
                    await NotificationService().requestPermission();
                if (!granted) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('通知の権限が許可されていません')),
                  );
                  return;
                }
              }
              setState(() => _enabled = v);
            },
          ),
          const Divider(height: 1),

          // 通知タイミング
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text(
              '通知タイミング',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
          ),
          _buildCheckTile('交換当日', _onDay, (v) {
            setState(() => _onDay = v ?? false);
          }),
          _buildCheckTile('1日前', _oneDayBefore, (v) {
            setState(() => _oneDayBefore = v ?? false);
          }),
          _buildCheckTile('3日前', _threeDaysBefore, (v) {
            setState(() => _threeDaysBefore = v ?? false);
          }),
          _buildCheckTile('1週間前', _oneWeekBefore, (v) {
            setState(() => _oneWeekBefore = v ?? false);
          }),

          const SizedBox(height: 8),
          const Divider(height: 1),

          // 通知時刻
          ListTile(
            title: const Text('通知時刻'),
            trailing: Text(
              '${_notifyTime.hour.toString().padLeft(2, '0')}:${_notifyTime.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
            ),
            onTap: _pickTime,
          ),
          const Divider(height: 1),

          // 説明
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(AppConstants.radiusButton),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline,
                      size: 18,
                      color:
                          theme.colorScheme.primary.withValues(alpha: 0.7)),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      '通知設定はすべてのアイテムに共通で適用されます。個別のアイテムの通知はアイテム詳細画面から変更できます。',
                      style: TextStyle(fontSize: 12, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckTile(
      String title, bool value, ValueChanged<bool?> onChanged) {
    return CheckboxListTile(
      title: Text(title, style: const TextStyle(fontSize: 15)),
      value: value,
      onChanged: _enabled ? onChanged : null,
      activeColor: Theme.of(context).colorScheme.primary,
      controlAffinity: ListTileControlAffinity.trailing,
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _notifyTime,
    );
    if (picked != null) {
      setState(() => _notifyTime = picked);
    }
  }
}
