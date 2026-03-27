import 'package:flutter/material.dart';
import '../../widgets/empty_state.dart';

class SaleScreen extends StatelessWidget {
  const SaleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'セール情報',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: const EmptyState(
        icon: Icons.local_fire_department,
        title: 'セール情報はまだありません',
        description: 'アイテムを登録すると\n関連商品のセール情報が表示されます',
      ),
    );
  }
}
