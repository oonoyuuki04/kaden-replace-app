import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../config/constants.dart';

/// カード型のShimmerローディング
class LoadingShimmer extends StatelessWidget {
  final int itemCount;

  const LoadingShimmer({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade100,
      period: const Duration(milliseconds: 1500),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        itemCount: itemCount,
        separatorBuilder: (_, _) =>
            const SizedBox(height: AppConstants.spacingSm),
        itemBuilder: (_, _) => Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppConstants.radiusCard),
          ),
        ),
      ),
    );
  }
}
