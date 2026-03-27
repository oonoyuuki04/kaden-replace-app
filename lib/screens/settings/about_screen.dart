import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../config/constants.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('アプリについて',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final version = snapshot.data?.version ?? '-';
          final buildNumber = snapshot.data?.buildNumber ?? '-';

          return ListView(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            children: [
              const SizedBox(height: AppConstants.spacingLg),
              // アプリアイコン
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.autorenew,
                    size: 40,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  AppConstants.appName,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  '交換時期をスマートに管理',
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'バージョン $version ($buildNumber)',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF9E9E9E),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXl),

              // 情報カード
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusCard),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: Column(
                  children: [
                    _buildRow('開発者', 'bjex'),
                    const Divider(height: 1),
                    _buildRow('フレームワーク', 'Flutter'),
                    const Divider(height: 1),
                    _buildRow('バックエンド', 'Firebase'),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),

              // ライセンス
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    showLicensePage(
                      context: context,
                      applicationName: AppConstants.appName,
                      applicationVersion: version,
                      applicationIcon: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Icon(
                          Icons.autorenew,
                          size: 48,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    );
                  },
                  child: const Text('オープンソースライセンス'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 14, color: Color(0xFF757575))),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
