import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/activities/models/activity.dart';
import '../../../domain/activities/use_cases/watch_activities.dart';
import 'calendar_state.dart';

class CalendarBloc extends Cubit<CalendarState> {
  final WatchActivities _watchActivities;
  final DateTime Function() _now;

  StreamSubscription<List<Activity>>? _activitiesSubscription;

  CalendarBloc(this._watchActivities, {DateTime Function() now = DateTime.now})
    : _now = now,
      super(CalendarState(today: now(), month: _firstDayOf(now())));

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

  /// Brings "today" up to date, for when the app comes back after midnight.
  /// The month shown stays as it is.
  void refreshToday() => emit(state.copyWith(today: _now()));

  void showPreviousMonth() => _showMonth(state.month.month - 1);

  void showNextMonth() => _showMonth(state.month.month + 1);

  void showToday() {
    final today = _now();
    emit(
      state.copyWith(
        today: today,
        month: _firstDayOf(today),
        clearSelectedDay: true,
      ),
    );
  }

  /// Selecting the same day again goes back to the whole month.
  void toggleDay(DateTime day) {
    emit(
      state.isSelected(day)
          ? state.copyWith(clearSelectedDay: true)
          : state.copyWith(selectedDay: day),
    );
  }

  void _showMonth(int month) {
    emit(
      state.copyWith(
        month: DateTime(state.month.year, month),
        clearSelectedDay: true,
      ),
    );
  }

  static DateTime _firstDayOf(DateTime date) => DateTime(date.year, date.month);

  @override
  Future<void> close() {
    _activitiesSubscription?.cancel();
    return super.close();
  }
}
