import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';

class DataContributionScreen extends ConsumerStatefulWidget {
  const DataContributionScreen({super.key});

  @override
  ConsumerState<DataContributionScreen> createState() =>
      _DataContributionScreenState();
}

class _DataContributionScreenState
    extends ConsumerState<DataContributionScreen> {
  bool? _enabled;

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(appUserProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('匿名データ提供',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('エラー: $e')),
        data: (user) {
          _enabled ??= user?.dataContribution ?? true;

          return ListView(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            children: [
              // 説明
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingMd),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.05),
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusCard),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.analytics_outlined,
                            color: theme.colorScheme.primary, size: 22),
                        const SizedBox(width: 8),
                        const Text(
                          'みんなの交換データ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '匿名化された交換サイクルデータを提供いただくことで、「みんなの交換周期」機能の精度向上に貢献できます。',
                      style: TextStyle(fontSize: 14, height: 1.6),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),

              // トグル
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusCard),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: SwitchListTile(
                  title: const Text('匿名データの提供'),
                  subtitle: Text(
                    _enabled! ? 'データを提供しています' : 'データを提供していません',
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: _enabled!,
                  activeTrackColor: theme.colorScheme.primary,
                  onChanged: (v) {
                    setState(() => _enabled = v);
                    // TODO: Firestoreのuser.dataContributionを更新
                  },
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),

              // 提供データの説明
              const Text(
                '提供されるデータ',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF757575),
                ),
              ),
              const SizedBox(height: 8),
              _buildDataItem(
                  Icons.category_outlined, 'カテゴリ・メーカー名', '例: 浄水器 / BRITA'),
              _buildDataItem(
                  Icons.loop, '交換サイクル', '例: 2ヶ月ごと'),
              _buildDataItem(
                  Icons.bar_chart, '実際の使用日数', '例: 平均58日'),
              const SizedBox(height: AppConstants.spacingMd),

              const Text(
                '提供されないデータ',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF757575),
                ),
              ),
              const SizedBox(height: 8),
              _buildDataItem(
                  Icons.person_off_outlined, '個人情報', 'ユーザーIDや位置情報等'),
              _buildDataItem(
                  Icons.note_alt_outlined, 'メモ・カスタム名', 'ユーザーが入力したテキスト'),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDataItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF757575)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w500)),
                Text(description,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF9E9E9E))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
