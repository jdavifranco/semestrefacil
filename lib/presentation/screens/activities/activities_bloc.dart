import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import '../../../domain/activities/models/activity.dart';
import '../../../domain/activities/use_cases/delete_activity.dart';
import '../../../domain/activities/use_cases/watch_activities.dart';
import 'activities_effect.dart';
import 'activities_state.dart';

class ActivitiesBloc extends Cubit<ActivitiesState> {
  final WatchActivities _watchActivities;
  final DeleteActivity _deleteActivity;
  final DateTime Function() _now;

  StreamSubscription<List<Activity>>? _activitiesSubscription;
  final _effectStreamController = BehaviorSubject<ActivitiesEffect>();
  Stream<ActivitiesEffect> get effectStream => _effectStreamController.stream;

  ActivitiesBloc(
    this._watchActivities,
    this._deleteActivity, {
    DateTime Function() now = DateTime.now,
  }) : _now = now,
       super(ActivitiesState(today: now()));

  void init() {
    emit(state.copyWith(isLoading: true, hasError: false));
    _activitiesSubscription?.cancel();
    _activitiesSubscription = _watchActivities().listen(
      (activities) => emit(
        state.copyWith(isLoading: false, today: _now(), activities: activities),
      ),
      onError: (_) => emit(state.copyWith(isLoading: false, hasError: true)),
    );
  }

  /// Brings "today" up to date, for when the app comes back after midnight:
  /// the countdowns would otherwise stay a day behind.
  void refreshToday() => emit(state.copyWith(today: _now()));

  void changeFilter(ActivityFilter filter) {
    emit(state.copyWith(filter: filter));
  }

  /// Null shows every discipline again.
  void changeDiscipline(String? disciplineId) {
    emit(
      disciplineId == null
          ? state.copyWith(clearDiscipline: true)
          : state.copyWith(disciplineId: disciplineId),
    );
  }

  void toggleDiscipline(String disciplineId) {
    final collapsed = {...state.collapsedDisciplineIds};
    if (!collapsed.remove(disciplineId)) collapsed.add(disciplineId);
    emit(state.copyWith(collapsedDisciplineIds: collapsed));
  }

  Future<void> delete(Activity activity) async {
    try {
      await _deleteActivity(activity.id);
      if (isClosed) return;
      _effectStreamController.add(ActivityDeletedEffect());
    } catch (_) {
      if (isClosed) return;
      _effectStreamController.add(ActivitiesErrorEffect());
    }
  }

  @override
  Future<void> close() {
    _activitiesSubscription?.cancel();
    _effectStreamController.close();
    return super.close();
  }
}
