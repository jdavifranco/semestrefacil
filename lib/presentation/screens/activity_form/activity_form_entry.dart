import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../di/di_setup.dart';
import 'activity_form_bloc.dart';
import 'activity_form_screen.dart';

class ActivityFormEntry extends StatelessWidget {
  static const path = '/activities/new';
  static const editPath = '/activities/:$idParameter/edit';
  static const idParameter = 'activityId';

  static String editLocation(String activityId) =>
      '/activities/${Uri.encodeComponent(activityId)}/edit';

  /// Null to add a new activity.
  final String? activityId;

  const ActivityFormEntry({super.key, this.activityId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ActivityFormBloc>(
      create: (_) => ActivityFormBloc(
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        activityId: activityId,
      )..init(),
      child: const ActivityFormScreen(),
    );
  }
}
