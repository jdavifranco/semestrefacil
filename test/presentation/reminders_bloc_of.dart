import 'package:semestrefacil/domain/activities/repository/activities_repository.dart';
import 'package:semestrefacil/domain/activities/use_cases/watch_activities.dart';
import 'package:semestrefacil/domain/reminders/repository/reminders_repository.dart';
import 'package:semestrefacil/domain/reminders/use_cases/get_reminder_settings.dart';
import 'package:semestrefacil/domain/reminders/use_cases/reminder_permission.dart';
import 'package:semestrefacil/domain/reminders/use_cases/save_reminder_settings.dart';
import 'package:semestrefacil/domain/reminders/use_cases/schedule_reminders.dart';
import 'package:semestrefacil/presentation/blocs/reminders_bloc/reminders_bloc.dart';

/// The app's reminders bloc, over fake repositories.
RemindersBloc remindersBlocOf(
  RemindersRepository reminders,
  ActivitiesRepository activities, {
  DateTime Function() now = DateTime.now,
}) {
  return RemindersBloc(
    GetReminderSettings(reminders),
    SaveReminderSettings(reminders),
    ReminderPermission(reminders),
    ScheduleReminders(reminders),
    WatchActivities(activities),
    now: now,
  );
}
