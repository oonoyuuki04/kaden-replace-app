import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(appUserProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('プロフィール',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('エラー: $e')),
        data: (user) {
          if (user == null) {
            return const Center(child: Text('ユーザー情報がありません'));
          }
          return ListView(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            children: [
              const SizedBox(height: AppConstants.spacingMd),
              // アバター
              Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor:
                      theme.colorScheme.primary.withValues(alpha: 0.1),
                  child: Icon(
                    Icons.person,
                    size: 40,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              // 認証状態
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    user.authProvider == 'anonymous'
                        ? 'ゲストユーザー'
                        : user.email ?? user.authProvider,
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXl),
              // 情報カード
              _buildInfoCard(context, [
                _buildInfoRow('ユーザーID', user.uid.substring(0, 8)),
                _buildInfoRow('認証方法', _authLabel(user.authProvider)),
                _buildInfoRow(
                    'プラン', user.isPremium ? 'プレミアム' : '無料プラン'),
                _buildInfoRow('登録アイテム数', '${user.itemCount}件'),
                _buildInfoRow(
                  '登録日',
                  '${user.createdAt.year}/${user.createdAt.month.toString().padLeft(2, '0')}/${user.createdAt.day.toString().padLeft(2, '0')}',
                ),
              ]),
              if (user.authProvider == 'anonymous') ...[
                const SizedBox(height: AppConstants.spacingLg),
                // アカウント連携の案内
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingMd),
                  decoration: BoxDecoration(
                    color: AppConstants.freeItemLimit > 0
                        ? const Color(0xFFFFF8E1)
                        : null,
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusCard),
                    border: Border.all(color: const Color(0xFFFFE082)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.warning_amber,
                              color: Colors.amber.shade700, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'データのバックアップ',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.amber.shade900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'ゲストアカウントはアプリを削除するとデータが失われます。Googleアカウントと連携してデータを保護しましょう。',
                        style: TextStyle(fontSize: 13, height: 1.5),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            // TODO: Google連携
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Google連携は今後対応予定です')),
                            );
                          },
                          icon: const Icon(Icons.link, size: 18),
                          label: const Text('Googleアカウントと連携'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, List<Widget> rows) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(children: rows),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: Color(0xFF757575)),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  String _authLabel(String provider) {
    switch (provider) {
      case 'anonymous':
        return 'ゲスト（匿名）';
      case 'google.com':
        return 'Google';
      case 'apple.com':
        return 'Apple';
      default:
        return provider;
    }
  }
}
