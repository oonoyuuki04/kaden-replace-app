import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'repositories/auth_repository.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 匿名ログイン（未ログインの場合のみ）
  final authRepo = AuthRepository();
  if (authRepo.currentUser == null) {
    await authRepo.signInAnonymously();
  }

  // ローカル通知初期化
  await NotificationService().initialize();

  runApp(
    const ProviderScope(
      child: KaedokiApp(),
    ),
  );
}
