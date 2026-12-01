import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/activities/activities_entry.dart';
import '../screens/activity_form/activity_form_entry.dart';
import '../screens/home/home_entry.dart';
import '../screens/syllabus_upload/syllabus_upload_entry.dart';

/// Owns the app's [GoRouter]. Each screen declares its own `path` on its entry
/// widget, and routes always build the entry, never the bare screen.
class NavigationController {
  final GlobalKey<NavigatorState> parentNavigatorKey =
      GlobalKey<NavigatorState>();

  late final GoRouter router = GoRouter(
    navigatorKey: parentNavigatorKey,
    initialLocation: HomeEntry.path,
    routes: [
      GoRoute(
        path: HomeEntry.path,
        pageBuilder: (context, state) {
          return getPage(child: const HomeEntry(), state: state);
        },
        // Nested under home, so `context.go` keeps home below them and the
        // back button always has somewhere to return to.
        routes: [
          GoRoute(
            path: ActivitiesEntry.path,
            pageBuilder: (context, state) {
              return getPage(child: const ActivitiesEntry(), state: state);
            },
          ),
          GoRoute(
            path: ActivityFormEntry.path,
            pageBuilder: (context, state) {
              return getPage(child: const ActivityFormEntry(), state: state);
            },
          ),
          GoRoute(
            path: ActivityFormEntry.editPath,
            pageBuilder: (context, state) {
              return getPage(
                child: ActivityFormEntry(
                  activityId:
                      state.pathParameters[ActivityFormEntry.idParameter],
                ),
                state: state,
              );
            },
          ),
          GoRoute(
            path: SyllabusUploadEntry.path,
            pageBuilder: (context, state) {
              return getPage(child: const SyllabusUploadEntry(), state: state);
            },
          ),
        ],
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
