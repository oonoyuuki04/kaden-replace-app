import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';

class ContactScreen extends ConsumerStatefulWidget {
  const ContactScreen({super.key});

  @override
  ConsumerState<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends ConsumerState<ContactScreen> {
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();
  String _category = 'バグ報告';

  @override
  void dispose() {
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('お問い合わせ',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        children: [
          // カテゴリ選択
          const Text('カテゴリ',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF757575))),
          const SizedBox(height: 4),
          DropdownButtonFormField<String>(
            initialValue: _category,
            items: const [
              DropdownMenuItem(value: 'バグ報告', child: Text('バグ報告')),
              DropdownMenuItem(value: '機能要望', child: Text('機能要望')),
              DropdownMenuItem(
                  value: 'アカウント削除', child: Text('アカウント削除')),
              DropdownMenuItem(value: 'その他', child: Text('その他')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _category = v);
            },
            decoration: const InputDecoration(),
          ),
          const SizedBox(height: AppConstants.spacingMd),

          // 件名
          const Text('件名',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF757575))),
          const SizedBox(height: 4),
          TextField(
            controller: _subjectController,
            decoration: const InputDecoration(hintText: 'お問い合わせ内容の要約'),
          ),
          const SizedBox(height: AppConstants.spacingMd),

          // 本文
          const Text('お問い合わせ内容',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF757575))),
          const SizedBox(height: 4),
          TextField(
            controller: _bodyController,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText: '詳しい内容をご記入ください',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: AppConstants.spacingLg),

          // 送信ボタン
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _send,
              icon: const Icon(Icons.mail_outline, size: 18),
              label: const Text('メールで送信'),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'メールアプリが起動します',
              style: TextStyle(
                fontSize: 12,
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _send() async {
    final uid = ref.read(currentUidProvider) ?? 'unknown';
    final subject =
        Uri.encodeComponent('[カエドキ] $_category: ${_subjectController.text}');
    final body = Uri.encodeComponent(
      '${_bodyController.text}\n\n---\nユーザーID: ${uid.substring(0, 8)}\nアプリ: ${AppConstants.appName} ${AppConstants.appVersion}',
    );
    final uri = Uri.parse('mailto:matchingplanet@gmail.com?subject=$subject&body=$body');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('メールアプリを開けませんでした')),
        );
      }
    }
  }
}
