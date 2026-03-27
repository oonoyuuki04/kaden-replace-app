import 'package:cloud_firestore/cloud_firestore.dart';

/// 交換サイクルの単位
enum CycleUnit {
  day('日'),
  week('週'),
  month('ヶ月'),
  year('年');

  final String label;
  const CycleUnit(this.label);

  static CycleUnit fromString(String value) {
    return CycleUnit.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => CycleUnit.month,
    );
  }
}

/// アイテムモデル
class Item {
  final String id;
  final String categoryId;
  final String categoryName;
  final String? makerId;
  final String makerName;
  final String? productName;
  final String? consumableName;
  final int cycleDays;
  final int cycleValue;
  final CycleUnit cycleUnit;
  final DateTime lastReplacedAt;
  final DateTime nextReplaceAt;
  final List<int> notifyBefore;
  final String notifyTime;
  final bool searchEnabled;
  final String? searchKeyword;
  final String? memo;
  final int replacementCount;
  final double? averageUsageDays;
  final bool isShared;
  final int? sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Item({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    this.makerId,
    required this.makerName,
    this.productName,
    this.consumableName,
    required this.cycleDays,
    required this.cycleValue,
    required this.cycleUnit,
    required this.lastReplacedAt,
    required this.nextReplaceAt,
    this.notifyBefore = const [7, 3, 0],
    this.notifyTime = '09:00',
    this.searchEnabled = true,
    this.searchKeyword,
    this.memo,
    this.replacementCount = 0,
    this.averageUsageDays,
    this.isShared = false,
    this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Firestoreドキュメントから生成
  factory Item.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Item(
      id: doc.id,
      categoryId: data['categoryId'] ?? '',
      categoryName: data['categoryName'] ?? '',
      makerId: data['makerId'],
      makerName: data['makerName'] ?? '',
      productName: data['productName'],
      consumableName: data['consumableName'],
      cycleDays: data['cycleDays'] ?? 60,
      cycleValue: data['cycleValue'] ?? 2,
      cycleUnit: CycleUnit.fromString(data['cycleUnit'] ?? 'month'),
      lastReplacedAt: (data['lastReplacedAt'] as Timestamp).toDate(),
      nextReplaceAt: (data['nextReplaceAt'] as Timestamp).toDate(),
      notifyBefore: List<int>.from(data['notifyBefore'] ?? [7, 3, 0]),
      notifyTime: data['notifyTime'] ?? '09:00',
      searchEnabled: data['searchEnabled'] ?? true,
      searchKeyword: data['searchKeyword'],
      memo: data['memo'],
      replacementCount: data['replacementCount'] ?? 0,
      averageUsageDays: (data['averageUsageDays'] as num?)?.toDouble(),
      isShared: data['isShared'] ?? false,
      sortOrder: data['sortOrder'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  /// Firestoreに保存するMap
  Map<String, dynamic> toFirestore() {
    return {
      'categoryId': categoryId,
      'categoryName': categoryName,
      'makerId': makerId,
      'makerName': makerName,
      'productName': productName,
      'consumableName': consumableName,
      'cycleDays': cycleDays,
      'cycleValue': cycleValue,
      'cycleUnit': cycleUnit.name,
      'lastReplacedAt': Timestamp.fromDate(lastReplacedAt),
      'nextReplaceAt': Timestamp.fromDate(nextReplaceAt),
      'notifyBefore': notifyBefore,
      'notifyTime': notifyTime,
      'searchEnabled': searchEnabled,
      'searchKeyword': searchKeyword,
      'memo': memo,
      'replacementCount': replacementCount,
      'averageUsageDays': averageUsageDays,
      'isShared': isShared,
      'sortOrder': sortOrder,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// 次回交換日をカレンダーベースで計算
  static DateTime calculateNextReplaceAt(
    DateTime lastReplaced,
    int cycleValue,
    CycleUnit cycleUnit,
  ) {
    switch (cycleUnit) {
      case CycleUnit.day:
        return lastReplaced.add(Duration(days: cycleValue));
      case CycleUnit.week:
        return lastReplaced.add(Duration(days: cycleValue * 7));
      case CycleUnit.month:
        var year = lastReplaced.year;
        var month = lastReplaced.month + cycleValue;
        while (month > 12) {
          month -= 12;
          year++;
        }
        final lastDay = DateTime(year, month + 1, 0).day;
        final day = lastReplaced.day > lastDay ? lastDay : lastReplaced.day;
        return DateTime(year, month, day);
      case CycleUnit.year:
        final year = lastReplaced.year + cycleValue;
        final lastDay = DateTime(year, lastReplaced.month + 1, 0).day;
        final day = lastReplaced.day > lastDay ? lastDay : lastReplaced.day;
        return DateTime(year, lastReplaced.month, day);
    }
  }

  /// cycleDaysの近似値を計算（ソート用）
  static int approximateCycleDays(int cycleValue, CycleUnit cycleUnit) {
    switch (cycleUnit) {
      case CycleUnit.day:
        return cycleValue;
      case CycleUnit.week:
        return cycleValue * 7;
      case CycleUnit.month:
        return (cycleValue * 30.44).round();
      case CycleUnit.year:
        return (cycleValue * 365.25).round();
    }
  }

  Item copyWith({
    String? categoryId,
    String? categoryName,
    String? makerId,
    String? makerName,
    String? productName,
    String? consumableName,
    int? cycleDays,
    int? cycleValue,
    CycleUnit? cycleUnit,
    DateTime? lastReplacedAt,
    DateTime? nextReplaceAt,
    List<int>? notifyBefore,
    String? notifyTime,
    bool? searchEnabled,
    String? searchKeyword,
    String? memo,
    int? replacementCount,
    double? averageUsageDays,
    bool? isShared,
    int? sortOrder,
  }) {
    return Item(
      id: id,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      makerId: makerId ?? this.makerId,
      makerName: makerName ?? this.makerName,
      productName: productName ?? this.productName,
      consumableName: consumableName ?? this.consumableName,
      cycleDays: cycleDays ?? this.cycleDays,
      cycleValue: cycleValue ?? this.cycleValue,
      cycleUnit: cycleUnit ?? this.cycleUnit,
      lastReplacedAt: lastReplacedAt ?? this.lastReplacedAt,
      nextReplaceAt: nextReplaceAt ?? this.nextReplaceAt,
      notifyBefore: notifyBefore ?? this.notifyBefore,
      notifyTime: notifyTime ?? this.notifyTime,
      searchEnabled: searchEnabled ?? this.searchEnabled,
      searchKeyword: searchKeyword ?? this.searchKeyword,
      memo: memo ?? this.memo,
      replacementCount: replacementCount ?? this.replacementCount,
      averageUsageDays: averageUsageDays ?? this.averageUsageDays,
      isShared: isShared ?? this.isShared,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
