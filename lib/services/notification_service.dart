import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../models/item.dart';

/// ローカル通知サービス
class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// 初期化
  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Tokyo'));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    _initialized = true;
  }

  /// 通知権限リクエスト（Android 13+）
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    return true;
  }

  /// アイテムの交換リマインダーをスケジュール
  Future<void> scheduleItemReminders(Item item) async {
    // 既存の通知をキャンセル
    await cancelItemReminders(item.id);

    final now = DateTime.now();

    for (final daysBefore in item.notifyBefore) {
      final notifyDate =
          item.nextReplaceAt.subtract(Duration(days: daysBefore));

      // 過去の日付はスキップ
      if (notifyDate.isBefore(now)) continue;

      // 通知時刻を設定（デフォルト09:00）
      final parts = item.notifyTime.split(':');
      final hour = int.tryParse(parts[0]) ?? 9;
      final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;

      final scheduledDate = DateTime(
        notifyDate.year,
        notifyDate.month,
        notifyDate.day,
        hour,
        minute,
      );

      if (scheduledDate.isBefore(now)) continue;

      final title = daysBefore == 0
          ? '今日が交換日です'
          : 'あと$daysBefore日で交換時期';
      final body =
          '${item.consumableName ?? item.categoryName}の交換時期が近づいています';

      final notificationId = _generateNotificationId(item.id, daysBefore);

      await _plugin.zonedSchedule(
        notificationId,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'item_reminder',
            '交換リマインダー',
            channelDescription: 'アイテムの交換時期をお知らせします',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  /// アイテムの通知をキャンセル
  Future<void> cancelItemReminders(String itemId) async {
    // 各daysBefore値に対応する通知をキャンセル
    for (final daysBefore in [0, 1, 3, 7, 14, 30]) {
      await _plugin.cancel(_generateNotificationId(itemId, daysBefore));
    }
  }

  /// 全通知をキャンセル
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  /// itemIdとdaysBeforeからユニークな通知IDを生成
  int _generateNotificationId(String itemId, int daysBefore) {
    return (itemId.hashCode + daysBefore) & 0x7FFFFFFF;
  }
}
