import 'package:flutter/material.dart';

/// ステマ規制対応のPRラベル（アフィリエイト商品に必ず表示）
class PrLabel extends StatelessWidget {
  const PrLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'PR：広告',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF9E9E9E),
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          'PR',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
