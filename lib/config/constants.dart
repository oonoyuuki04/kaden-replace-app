/// アプリ全体の定数
class AppConstants {
  // アプリ情報
  static const appName = 'カエドキ';
  static const appVersion = '1.0.0';

  // 無料プランの制限
  static const freeItemLimit = 10;

  // 通知制限
  static const maxNotificationsPerDay = 5;
  static const overdueMaxNotifications = 3;
  static const overdueStopAfterDays = 14;

  // キャッシュ
  static const productCacheHours = 24;
  static const priceCacheDays = 180;

  // Shimmerタイムアウト
  static const shimmerTimeoutSeconds = 10;

  // レート制限
  static const makerAddLimitPerDay = 5;
  static const searchLimitPerMinute = 5;

  // スペーシング（4dpグリッド）
  static const spacingXs = 4.0;
  static const spacingSm = 8.0;
  static const spacingMd = 16.0;
  static const spacingLg = 24.0;
  static const spacingXl = 32.0;
  static const spacingXxl = 48.0;

  // 角丸
  static const radiusCard = 12.0;
  static const radiusButton = 8.0;
  static const radiusBadge = 4.0;
  static const radiusDialog = 16.0;

  // タッチターゲット最小サイズ
  static const minTouchTarget = 48.0;
}
