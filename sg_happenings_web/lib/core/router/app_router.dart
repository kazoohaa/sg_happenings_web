import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../pages/add_category/add_category_page.dart';
import '../../pages/add_event/add_event_page.dart';
import '../../pages/add_user/add_user_page.dart';
import '../../pages/categories/categories_page.dart';
import '../../pages/dashboard/dashboard_page.dart';
import '../../pages/event_poster_history/event_poster_history.dart';
import '../../pages/event_poster_management/event_poster_management.dart';
import '../../pages/events_verification_history/events_verification_history_page.dart';
import '../../pages/events_verification/events_verification_page.dart';
import '../../pages/events/events_page.dart';
import '../../pages/login/login_page.dart';
import '../../pages/notifications/notifications_page.dart';
import '../../pages/send_notifications/send_notifications_page.dart';
import '../../pages/user_management/user_management_page.dart';
import 'routes.dart';

class AppRouter {
  AppRouter();

  late final GoRouter router = GoRouter(
    initialLocation: Routes.login,
    routes: [
      GoRoute(
        path: Routes.login,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: LoginPage(),
        ),
      ),
      GoRoute(
        path: Routes.dashboard,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: DashboardPage(),
        ),
      ),
      GoRoute(
        path: Routes.categories,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: CategoriesPage(),
        ),
      ),
      GoRoute(
        path: Routes.addCategory,
        pageBuilder: (context, state) => NoTransitionPage(
          child: AddCategoryPage(
            initialCategory:
                state.extra is Map<String, dynamic> ? (state.extra as Map<String, dynamic>) : null,
          ),
        ),
      ),
      GoRoute(
        path: Routes.events,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: EventsPage(),
        ),
      ),
      GoRoute(
        path: Routes.eventsVerification,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: EventsVerificationPage(),
        ),
      ),
      GoRoute(
        path: Routes.eventsVerificationHistory,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: EventsVerificationHistoryPage(),
        ),
      ),
      GoRoute(
        path: Routes.addEvent,
        pageBuilder: (context, state) => NoTransitionPage(
          child: AddEventPage(
            initialEvent: state.extra is Map<String, dynamic> ? (state.extra as Map<String, dynamic>) : null,
          ),
        ),
      ),
      GoRoute(
        path: Routes.notifications,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: NotificationsPage(),
        ),
      ),
      GoRoute(
        path: Routes.sendNotifications,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: SendNotificationsPage(),
        ),
      ),
      GoRoute(
        path: Routes.userManagement,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: UserManagementPage(),
        ),
      ),
      GoRoute(
        path: Routes.addUser,
        pageBuilder: (context, state) => NoTransitionPage(
          child: AddUserPage(
            initialUser:
                state.extra is Map<String, dynamic> ? (state.extra as Map<String, dynamic>) : null,
          ),
        ),
      ),
      GoRoute(
        path: Routes.eventPosterManagement,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: EventPosterManagementPage(),
        ),
      ),
      GoRoute(
        path: Routes.eventPosterHistory,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: EventPosterHistoryPage(),
        ),
      ),
    ],
    errorPageBuilder: (context, state) => const NoTransitionPage(
      child: _NotFoundPage(),
    ),
  );
}

class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Page not found',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.go(Routes.login),
              child: const Text('Go to login'),
            ),
          ],
        ),
      ),
    );
  }
}
