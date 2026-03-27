import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item.dart';
import '../models/replacement_history.dart';

/// アイテムリポジトリ
class ItemRepository {
  final FirebaseFirestore _firestore;

  ItemRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// ユーザーのアイテムコレクション参照
  CollectionReference _itemsRef(String uid) =>
      _firestore.collection('users').doc(uid).collection('items');

  /// アイテム一覧をリアルタイム購読（nextReplaceAt昇順）
  Stream<List<Item>> watchItems(String uid) {
    return _itemsRef(uid)
        .orderBy('nextReplaceAt', descending: false)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Item.fromFirestore(doc)).toList());
  }

  /// アイテム1件取得
  Future<Item?> getItem(String uid, String itemId) async {
    final doc = await _itemsRef(uid).doc(itemId).get();
    if (!doc.exists) return null;
    return Item.fromFirestore(doc);
  }

  /// アイテム追加
  Future<String> addItem(String uid, Item item) async {
    final docRef = await _itemsRef(uid).add(item.toFirestore());

    // ユーザーのitemCountをインクリメント
    await _firestore.collection('users').doc(uid).update({
      'itemCount': FieldValue.increment(1),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });

    return docRef.id;
  }

  /// アイテム更新
  Future<void> updateItem(String uid, String itemId, Item item) async {
    await _itemsRef(uid).doc(itemId).update(item.toFirestore());
  }

  /// アイテム削除
  Future<void> deleteItem(String uid, String itemId) async {
    await _itemsRef(uid).doc(itemId).delete();

    await _firestore.collection('users').doc(uid).update({
      'itemCount': FieldValue.increment(-1),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  /// 交換実行（lastReplacedAt更新 + 履歴追加）
  Future<void> replaceItem(String uid, String itemId) async {
    final item = await getItem(uid, itemId);
    if (item == null) return;

    final now = DateTime.now();
    final usageDays = now.difference(item.lastReplacedAt).inDays;
    final nextReplaceAt = Item.calculateNextReplaceAt(
      now,
      item.cycleValue,
      item.cycleUnit,
    );

    // アイテム更新
    await _itemsRef(uid).doc(itemId).update({
      'lastReplacedAt': Timestamp.fromDate(now),
      'nextReplaceAt': Timestamp.fromDate(nextReplaceAt),
      'replacementCount': FieldValue.increment(1),
      'updatedAt': Timestamp.fromDate(now),
    });

    // 履歴追加
    final history = ReplacementHistory(
      id: '',
      replacedAt: now,
      previousReplacedAt: item.lastReplacedAt,
      usageDays: usageDays,
      createdAt: now,
    );
    await _itemsRef(uid)
        .doc(itemId)
        .collection('history')
        .add(history.toFirestore());
  }

  /// 交換履歴を取得（新しい順）
  Stream<List<ReplacementHistory>> watchHistory(String uid, String itemId) {
    return _itemsRef(uid)
        .doc(itemId)
        .collection('history')
        .orderBy('replacedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReplacementHistory.fromFirestore(doc))
            .toList());
  }
}
