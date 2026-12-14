import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/syllabus/models/syllabus_draft.dart';
import '../screens/activities/activities_entry.dart';
import '../screens/activity_form/activity_form_entry.dart';
import '../screens/calendar/calendar_entry.dart';
import '../screens/discipline_photos/discipline_photos_entry.dart';
import '../screens/disciplines/disciplines_entry.dart';
import '../screens/reminders/reminders_entry.dart';
import '../screens/syllabus_review/syllabus_review_entry.dart';
import '../screens/syllabus_upload/syllabus_upload_entry.dart';
import 'main_screen_navigation.dart';

/// Owns the app's [GoRouter]. Each screen declares its own `path` on its entry
/// widget, and routes always build the entry, never the bare screen.
class NavigationController {
  final GlobalKey<NavigatorState> parentNavigatorKey =
      GlobalKey<NavigatorState>();

  late final GoRouter router = GoRouter(
    navigatorKey: parentNavigatorKey,
    initialLocation: ActivitiesEntry.path,
    routes: [
      // The tabs of the bottom bar. Each one keeps its screen, with its scroll
      // and filters, while another tab is open.
      StatefulShellRoute(
        navigatorContainerBuilder: MainScreenNavigation.buildTabs,
        pageBuilder: (context, state, navigationShell) {
          return getPage(
            child: MainScreenNavigation(navigationShell: navigationShell),
            state: state,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ActivitiesEntry.path,
                pageBuilder: (context, state) {
                  return getPage(child: const ActivitiesEntry(), state: state);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: CalendarEntry.path,
                pageBuilder: (context, state) {
                  return getPage(child: const CalendarEntry(), state: state);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: DisciplinesEntry.path,
                pageBuilder: (context, state) {
                  return getPage(child: const DisciplinesEntry(), state: state);
                },
              ),
            ],
          ),
        ],
      ),
      // Pushed over the bar, so they cover it and the back button returns to
      // the tab they were opened from.
      GoRoute(
        parentNavigatorKey: parentNavigatorKey,
        path: ActivityFormEntry.path,
        pageBuilder: (context, state) {
          return getPage(child: const ActivityFormEntry(), state: state);
        },
      ),
      GoRoute(
        parentNavigatorKey: parentNavigatorKey,
        path: ActivityFormEntry.editPath,
        pageBuilder: (context, state) {
          return getPage(
            child: ActivityFormEntry(
              activityId: state.pathParameters[ActivityFormEntry.idParameter],
            ),
            state: state,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: parentNavigatorKey,
        path: DisciplinePhotosEntry.path,
        pageBuilder: (context, state) {
          return getPage(
            child: DisciplinePhotosEntry(
              disciplineId:
                  state.pathParameters[DisciplinePhotosEntry.idParameter]!,
            ),
            state: state,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: parentNavigatorKey,
        path: RemindersEntry.path,
        pageBuilder: (context, state) {
          return getPage(child: const RemindersEntry(), state: state);
        },
      ),
      GoRoute(
        parentNavigatorKey: parentNavigatorKey,
        path: SyllabusUploadEntry.path,
        pageBuilder: (context, state) {
          return getPage(child: const SyllabusUploadEntry(), state: state);
        },
      ),
      GoRoute(
        parentNavigatorKey: parentNavigatorKey,
        path: SyllabusReviewEntry.path,
        // The draft only exists in memory: without it, as after the app was
        // killed, there is nothing to review.
        redirect: (context, state) =>
            state.extra is SyllabusDraft ? null : SyllabusUploadEntry.path,
        pageBuilder: (context, state) {
          return getPage(
            child: SyllabusReviewEntry(draft: state.extra! as SyllabusDraft),
            state: state,
          );
        },
      ),
    ],
  );

  static Page<void> getPage({
    required Widget child,
    required GoRouterState state,
  }) {
    return MaterialPage<void>(key: state.pageKey, child: child);
  }
}
