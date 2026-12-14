import '../../activities/models/activity.dart';
import 'reminder_settings.dart';

/// A notice about an [activity], sent [leadDays] days before it.
class Reminder {
  final Activity activity;
  final int leadDays;

  /// In the phone's time zone.
  final DateTime time;

  const Reminder({
    required this.activity,
    required this.leadDays,
    required this.time,
  });
}

/// What a notification says.
class ReminderMessage {
  final String title;
  final String body;

  const ReminderMessage({required this.title, required this.body});
}

/// Android keeps at most 500 alarms per app and drops the rest. The plan is
/// made again every time the app opens, so the later ones get their turn.
const maxReminders = 200;

/// The reminders still ahead of [now], the closest first.
List<Reminder> planReminders({
  required List<Activity> activities,
  required ReminderSettings settings,
  required DateTime now,
}) {
  final reminders = [
    for (final activity in activities)
      for (final leadDays in settings.leadDays)
        Reminder(
          activity: activity,
          leadDays: leadDays,
          // Through the calendar, not by subtracting hours: a day can have 23
          // or 25 of them.
          time: DateTime(
            activity.date.year,
            activity.date.month,
            activity.date.day - leadDays,
            settings.minuteOfDay ~/ 60,
            settings.minuteOfDay % 60,
          ),
        ),
  ].where((reminder) => reminder.time.isAfter(now)).toList();

  reminders.sort((a, b) => a.time.compareTo(b.time));
  return reminders.take(maxReminders).toList();
}
