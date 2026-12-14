import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/activities/models/activity.dart';
import '../../../domain/activities/use_cases/watch_activities.dart';
import '../../../domain/reminders/models/reminder.dart';
import '../../../domain/reminders/models/reminder_settings.dart';
import '../../../domain/reminders/use_cases/get_reminder_settings.dart';
import '../../../domain/reminders/use_cases/reminder_permission.dart';
import '../../../domain/reminders/use_cases/save_reminder_settings.dart';
import '../../../domain/reminders/use_cases/schedule_reminders.dart';
import 'reminders_state.dart';

/// Lives as long as the app, so any change to the activities, wherever it was
/// made, reaches the scheduled reminders.
class RemindersBloc extends Cubit<RemindersState> {
  final SaveReminderSettings _saveSettings;
  final ReminderPermission _permission;
  final ScheduleReminders _scheduleReminders;
  final WatchActivities _watchActivities;
  final DateTime Function() _now;

  StreamSubscription<List<Activity>>? _activitiesSubscription;

  /// Null until the first reading: before it, scheduling would wipe the
  /// reminders.
  List<Activity>? _activities;
  ReminderMessage Function(Reminder reminder)? _describe;

  var _isScheduling = false;
  var _needsScheduling = false;

  RemindersBloc(
    GetReminderSettings getSettings,
    this._saveSettings,
    this._permission,
    this._scheduleReminders,
    this._watchActivities, {
    this._now = DateTime.now,
  }) : super(RemindersState(settings: getSettings()));

  /// Called once the app has a language, and again when it changes, since the
  /// scheduled reminders carry their text.
  void start(ReminderMessage Function(Reminder reminder) describe) {
    _describe = describe;
    if (_activitiesSubscription == null) {
      _activitiesSubscription = _watchActivities().listen((activities) {
        _activities = activities;
        _schedule();
      }, onError: (_) => emit(state.copyWith(hasError: true)));
      refresh();
    } else {
      _schedule();
    }
  }

  /// For when the app comes back: the student may have changed the permission
  /// or the time zone, and later reminders may now fit in the plan.
  Future<void> refresh() async {
    try {
      final isAllowed = await _permission.isGranted();
      if (isClosed) return;
      emit(state.copyWith(isAllowed: isAllowed));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(hasError: true));
    }
    await _schedule();
  }

  /// Turns on even when the permission is refused. The app then shows that the
  /// reminders are blocked, and how to fix it.
  Future<void> turnOn() async {
    var isAllowed = false;
    try {
      isAllowed = await _permission.request();
    } catch (_) {
      // The same as a refusal.
    }
    if (isClosed) return;
    emit(state.copyWith(isAllowed: isAllowed));
    await _change(state.settings.copyWith(status: ReminderStatus.on));
  }

  Future<void> turnOff() =>
      _change(state.settings.copyWith(status: ReminderStatus.off));

  /// The last one stays: with none, the reminders would be on and never come.
  Future<void> toggleLeadDays(int days) async {
    final leadDays = {...state.settings.leadDays};
    if (!leadDays.remove(days)) leadDays.add(days);
    if (leadDays.isEmpty) return;
    await _change(state.settings.copyWith(leadDays: leadDays));
  }

  Future<void> changeTime(int minuteOfDay) =>
      _change(state.settings.copyWith(minuteOfDay: minuteOfDay));

  Future<void> openPhoneSettings() async {
    try {
      await _permission.openPhoneSettings();
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(hasError: true));
    }
  }

  Future<void> _change(ReminderSettings settings) async {
    emit(state.copyWith(settings: settings));
    try {
      await _saveSettings(settings);
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(hasError: true));
    }
    await _schedule();
  }

  /// One run at a time, since each clears the previous reminders and then adds
  /// the new ones. A change during a run leads to another, with the latest
  /// activities and settings.
  Future<void> _schedule() async {
    if (_isScheduling) {
      _needsScheduling = true;
      return;
    }
    _isScheduling = true;
    try {
      do {
        _needsScheduling = false;
        await _scheduleOnce();
      } while (_needsScheduling && !isClosed);
    } finally {
      _isScheduling = false;
    }
  }

  Future<void> _scheduleOnce() async {
    final activities = _activities;
    final describe = _describe;
    if (isClosed || activities == null || describe == null) return;
    try {
      final scheduled = await _scheduleReminders(
        activities: activities,
        settings: state.settings,
        now: _now(),
        describe: describe,
      );
      if (isClosed) return;
      emit(state.copyWith(hasError: false, scheduled: scheduled));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(hasError: true, scheduled: const []));
    }
  }

  @override
  Future<void> close() {
    _activitiesSubscription?.cancel();
    return super.close();
  }
}
