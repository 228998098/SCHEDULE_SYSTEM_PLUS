import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/widgets/app_navigation_bar.dart';
import '../../presentation/pages/dashboard_page.dart';
import '../../presentation/pages/today_duty_page.dart';
import '../../presentation/pages/scheduling_page.dart';
import '../../presentation/pages/personnel_page.dart';
import '../../presentation/pages/posts_page.dart';
import '../../presentation/pages/rotation_pool_page.dart';
import '../../presentation/pages/statistics_page.dart';
import '../../presentation/pages/settings_page.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/dashboard',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          final currentLocation = state.uri.path;
          return MainLayout(
            currentRoute: currentLocation,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DashboardPage()),
          ),
          GoRoute(
            path: '/today-duty',
            name: 'today-duty',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: TodayDutyPage()),
          ),
          GoRoute(
            path: '/scheduling',
            name: 'scheduling',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SchedulingPage()),
          ),
          GoRoute(
            path: '/personnel',
            name: 'personnel',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: PersonnelPage()),
          ),
          GoRoute(
            path: '/posts',
            name: 'posts',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: PostsPage()),
          ),
          GoRoute(
            path: '/rotation-pool',
            name: 'rotation-pool',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: RotationPoolPage()),
          ),
          GoRoute(
            path: '/statistics',
            name: 'statistics',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: StatisticsPage()),
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsPage()),
          ),
        ],
      ),
    ],
  );
}

class MainLayout extends StatelessWidget {
  final Widget child;
  final String currentRoute;

  const MainLayout({
    super.key,
    required this.child,
    required this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Row(
        children: [
          AppNavigationBar(currentRoute: currentRoute),
          Expanded(child: child),
        ],
      ),
    );
  }
}
