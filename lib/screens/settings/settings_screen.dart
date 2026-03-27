import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '設定',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        children: [
          _buildSection(context, 'アカウント', [
            _buildTile(context, Icons.person_outline, 'プロフィール',
                () => context.push('/settings/profile')),
            _buildTile(context, Icons.workspace_premium_outlined, 'プレミアム',
                () => context.push('/settings/premium')),
          ]),
          _buildSection(context, '通知', [
            _buildTile(context, Icons.notifications_outlined, '通知設定',
                () => context.push('/settings/notifications')),
          ]),
          _buildSection(context, 'データ', [
            _buildTile(context, Icons.people_outline, '匿名データ提供',
                () => context.push('/settings/data-contribution')),
          ]),
          _buildSection(context, 'その他', [
            _buildTile(context, Icons.description_outlined, '利用規約',
                () => context.push('/settings/terms')),
            _buildTile(context, Icons.shield_outlined, 'プライバシーポリシー',
                () => context.push('/settings/privacy')),
            _buildTile(context, Icons.gavel_outlined, '特定商取引法に基づく表記',
                () => context.push('/settings/commercial-law')),
            _buildTile(context, Icons.mail_outline, 'お問い合わせ',
                () => context.push('/settings/contact')),
            _buildTile(context, Icons.info_outline, 'アプリについて',
                () => context.push('/settings/about')),
          ]),
          const SizedBox(height: AppConstants.spacingXxl),
        ],
      ),
    );
  }

  Widget _buildSection(
      BuildContext context, String title, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF757575),
            ),
          ),
        ),
        ...tiles,
      ],
    );
  }

  Widget _buildTile(
      BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title, style: const TextStyle(fontSize: 15)),
      trailing: const Icon(Icons.chevron_right, color: Color(0xFFBDBDBD)),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}
