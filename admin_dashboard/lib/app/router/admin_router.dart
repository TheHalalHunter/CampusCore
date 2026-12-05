import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/admin_auth_provider.dart';
import '../../core/utils/api_client.dart';
import '../../presentation/screens/auth/admin_login_screen.dart';
import '../../presentation/screens/dashboard/dashboard_screen.dart';
import '../../presentation/screens/users/users_screen.dart';
import '../../presentation/screens/resources/moderation_screen.dart';
import '../../presentation/screens/departments/departments_screen.dart';
import '../../presentation/screens/reports/reports_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/exam_lock/exam_lock_screen.dart';
import '../../presentation/screens/courses/courses_management_screen.dart';
import '../../presentation/screens/gamification/gamification_screen.dart';
import '../../presentation/screens/community/community_moderation_screen.dart';
import '../../presentation/screens/universities/universities_screen.dart';
import '../../presentation/screens/analytics/analytics_screen.dart';
import '../../presentation/shell/admin_shell.dart';

/// A [ChangeNotifier] that bridges Riverpod auth state to GoRouter's
/// refreshListenable, so the router re-evaluates its redirect on every
/// auth change without being recreated from scratch.
class _AuthNotifierBridge extends ChangeNotifier {
  _AuthNotifierBridge(this._ref) {
    _ref.listen<bool>(
      adminAuthProvider.select((s) => s.isAuthenticated),
      (_, __) => notifyListeners(),
    );
  }

  final Ref _ref;

  bool get isAuthenticated =>
      _ref.read(adminAuthProvider).isAuthenticated;
}

final adminRouterProvider = Provider<GoRouter>((ref) {
  final bridge = _AuthNotifierBridge(ref);

  // When the backend rejects the stored token (401), the API client clears
  // it and fires this — the auth state flips to unauthenticated, the bridge
  // notifies the router and the user is redirected to the login screen
  // instead of being left on a blank, data-less screen.
  adminApi.onSessionExpired =
      () => ref.read(adminAuthProvider.notifier).sessionExpired();

  final router = GoRouter(
    initialLocation: AdminRoutes.login,
    refreshListenable: bridge,
    redirect: (context, state) {
      final authed = bridge.isAuthenticated;
      final isLoginRoute = state.matchedLocation == AdminRoutes.login;
      if (!authed && !isLoginRoute) return AdminRoutes.login;
      if (authed && isLoginRoute) return AdminRoutes.dashboard;
      return null;
    },
    routes: [
      GoRoute(
        path: AdminRoutes.login,
        builder: (_, __) => const AdminLoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
              path: AdminRoutes.dashboard,
              builder: (_, __) => const DashboardScreen()),
          GoRoute(
              path: AdminRoutes.users,
              builder: (_, __) => const UsersScreen()),
          GoRoute(
              path: AdminRoutes.moderation,
              builder: (_, __) => const ModerationScreen()),
          GoRoute(
              path: AdminRoutes.community,
              builder: (_, __) => const CommunityModerationScreen()),
          GoRoute(
              path: AdminRoutes.departments,
              builder: (_, __) => const DepartmentsScreen()),
          GoRoute(
              path: AdminRoutes.reports,
              builder: (_, __) => const ReportsScreen()),
          GoRoute(
              path: AdminRoutes.settings,
              builder: (_, __) => const SettingsScreen()),
          GoRoute(
              path: AdminRoutes.examLock,
              builder: (_, __) => const ExamLockScreen()),
          GoRoute(
              path: AdminRoutes.courses,
              builder: (_, __) => const CoursesManagementScreen()),
          GoRoute(
              path: AdminRoutes.gamification,
              builder: (_, __) => const GamificationScreen()),
          GoRoute(
              path: AdminRoutes.universities,
              builder: (_, __) => const UniversitiesScreen()),
          GoRoute(
              path: AdminRoutes.analytics,
              builder: (_, __) => const AnalyticsScreen()),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    bridge.dispose();
    adminApi.onSessionExpired = null;
  });
  return router;
});

class AdminRoutes {
  static const String login      = '/';
  static const String dashboard  = '/dashboard';
  static const String users      = '/users';
  static const String moderation = '/moderation';
  static const String departments = '/departments';
  static const String reports    = '/reports';
  static const String settings   = '/settings';
  static const String examLock   = '/exam-lock';
  static const String courses    = '/courses';
  static const String gamification = '/gamification';
  static const String community  = '/community';
  static const String universities = '/universities';
  static const String analytics  = '/analytics';
}
