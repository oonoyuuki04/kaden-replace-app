import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/item.dart';
import '../repositories/item_repository.dart';
import '../widgets/status_icon.dart';
import 'auth_provider.dart';

/// ItemRepositoryプロバイダー
final itemRepositoryProvider = Provider<ItemRepository>((ref) {
  return ItemRepository();
});

/// アイテム一覧ストリーム（nextReplaceAt昇順）
final itemsStreamProvider = StreamProvider<List<Item>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const Stream.empty();
  return ref.watch(itemRepositoryProvider).watchItems(uid);
});

/// ステータス別カウント
final itemCountsProvider = Provider<({int overdue, int soon, int ok})>((ref) {
  final items = ref.watch(itemsStreamProvider).value ?? [];
  final now = DateTime.now();

  int overdue = 0;
  int soon = 0;
  int ok = 0;

  for (final item in items) {
    final remaining = item.nextReplaceAt.difference(now).inDays;
    if (remaining < 0) {
      overdue++;
    } else if (remaining <= 7) {
      soon++;
    } else {
      ok++;
    }
  }

  return (overdue: overdue, soon: soon, ok: ok);
});

/// アイテムからItemStatusを算出
ItemStatus getItemStatus(Item item) {
  final remaining = item.nextReplaceAt.difference(DateTime.now()).inDays;
  if (remaining < 0) return ItemStatus.overdue;
  if (remaining <= 7) return ItemStatus.soon;
  return ItemStatus.ok;
}

/// アイテムから残り日数テキストを算出
String getRemainingText(Item item) {
  final remaining = item.nextReplaceAt.difference(DateTime.now()).inDays;
  if (remaining < 0) return '${-remaining}日超過';
  if (remaining == 0) return '今日が交換日';
  return 'あと$remaining日';
}
