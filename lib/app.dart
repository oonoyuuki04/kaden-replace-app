import 'package:flutter/material.dart';
import 'config/theme.dart';
import 'config/constants.dart';
import 'config/router.dart';

class KaedokiApp extends StatelessWidget {
  const KaedokiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.light, // v1.0: ライトモード固定
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
    );
  }
}
