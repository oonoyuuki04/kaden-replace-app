import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/home/home_screen.dart';
import '../screens/sale/sale_screen.dart';
import '../screens/stats/stats_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/add_item/add_item_screen.dart';
import '../screens/item_detail/item_detail_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/settings/profile_screen.dart';
import '../screens/settings/premium_screen.dart';
import '../screens/settings/notification_settings_screen.dart';
import '../screens/settings/data_contribution_screen.dart';
import '../screens/settings/about_screen.dart';
import '../screens/settings/legal_screen.dart';
import '../screens/settings/contact_screen.dart';
import '../widgets/bottom_nav_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const OnboardingScreen(),
    ),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => BottomNavShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HomeScreen(),
          ),
        ),
        GoRoute(
          path: '/sale',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SaleScreen(),
          ),
        ),
        GoRoute(
          path: '/stats',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: StatsScreen(),
          ),
        ),
        GoRoute(
          path: '/settings',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SettingsScreen(),
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/add-item',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddItemScreen(),
    ),
    GoRoute(
      path: '/item/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return ItemDetailScreen(itemId: id);
      },
    ),
    GoRoute(
      path: '/settings/profile',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/settings/premium',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const PremiumScreen(),
    ),
    GoRoute(
      path: '/settings/notifications',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const NotificationSettingsScreen(),
    ),
    GoRoute(
      path: '/settings/data-contribution',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const DataContributionScreen(),
    ),
    GoRoute(
      path: '/settings/about',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AboutScreen(),
    ),
    GoRoute(
      path: '/settings/terms',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const LegalScreen(
        title: '利用規約',
        content: termsOfService,
      ),
    ),
    GoRoute(
      path: '/settings/privacy',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const LegalScreen(
        title: 'プライバシーポリシー',
        content: privacyPolicy,
      ),
    ),
    GoRoute(
      path: '/settings/commercial-law',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const LegalScreen(
        title: '特定商取引法に基づく表記',
        content: commercialLaw,
      ),
    ),
    GoRoute(
      path: '/settings/contact',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ContactScreen(),
    ),
  ],
);
