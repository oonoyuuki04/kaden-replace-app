import 'package:cloud_firestore/cloud_firestore.dart';

/// 交換履歴モデル
class ReplacementHistory {
  final String id;
  final DateTime replacedAt;
  final DateTime previousReplacedAt;
  final int usageDays;
  final String? memo;
  final DateTime createdAt;

  const ReplacementHistory({
    required this.id,
    required this.replacedAt,
    required this.previousReplacedAt,
    required this.usageDays,
    this.memo,
    required this.createdAt,
  });

  factory ReplacementHistory.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReplacementHistory(
      id: doc.id,
      replacedAt: (data['replacedAt'] as Timestamp).toDate(),
      previousReplacedAt: (data['previousReplacedAt'] as Timestamp).toDate(),
      usageDays: data['usageDays'] ?? 0,
      memo: data['memo'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'replacedAt': Timestamp.fromDate(replacedAt),
      'previousReplacedAt': Timestamp.fromDate(previousReplacedAt),
      'usageDays': usageDays,
      'memo': memo,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
