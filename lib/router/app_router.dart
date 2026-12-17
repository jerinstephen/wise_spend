import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/accounts/accounts_screen.dart';
import '../features/accounts/balance_history_screen.dart';
import '../features/accounts/cc_activity_screen.dart';
import '../features/accounts/credit_card_detail_screen.dart';
import '../features/accounts/vendor_directory_screen.dart';
import '../features/activity/activity_screen.dart';
import '../features/alerts/alerts_screen.dart';
import '../features/insights/insights_screen.dart';
import '../features/insights/label_spending_screen.dart';
import '../features/mindful/mindful_screen.dart';
import '../features/plan/deductions_screen.dart';
import '../features/plan/plan_screen.dart';
import '../features/plan/set_pace_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/today/today_screen.dart';
import '../features/trips/trips_screen.dart';

GoRouter createAppRouter() {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/today',
    redirect: (context, state) {
      final uri = state.uri;
      if (uri.scheme == 'smsworkbench') {
        if (uri.host == 'accounts' && uri.path.isNotEmpty) {
          return '/accounts${uri.path}';
        }
        return switch (uri.host) {
          'plan' => '/plan',
          'activity' => '/activity',
          'insights' => '/insights',
          'accounts' => '/accounts',
          'settings' => '/settings',
          'alerts' => '/alerts',
          _ => '/today',
        };
      }
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _WorkbenchShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/today',
                builder: (context, state) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/activity',
                builder: (context, state) => const ActivityScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/plan',
                builder: (context, state) => const PlanScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/insights',
                builder: (context, state) => const InsightsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/accounts',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AccountsScreen(),
        routes: [
          GoRoute(
            path: 'balance-history',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => BalanceHistoryScreen(
              initialAccountId: state.uri.queryParameters['accountId'],
            ),
          ),
          GoRoute(
            path: 'cc-activity',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => CcActivityScreen(
              initialCardId: state.uri.queryParameters['cardId'],
            ),
          ),
          GoRoute(
            path: 'vendors',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const VendorDirectoryScreen(),
          ),
          GoRoute(
            path: 'card/:cardId',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => CreditCardDetailScreen(
              cardId: state.pathParameters['cardId']!,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/deductions',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const DeductionsScreen(),
      ),
      GoRoute(
        path: '/trips',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const TripsScreen(),
      ),
      GoRoute(
        path: '/mindful',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const MindfulScreen(),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/alerts',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AlertsScreen(),
      ),
      GoRoute(
        path: '/label-spending',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const LabelSpendingScreen(),
      ),
      GoRoute(
        path: '/set-pace',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SetYourPaceScreen(),
      ),
    ],
  );
}

class _WorkbenchShell extends StatelessWidget {
  const _WorkbenchShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings),
            label: 'Plan',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Insights',
          ),
        ],
      ),
    );
  }
}
