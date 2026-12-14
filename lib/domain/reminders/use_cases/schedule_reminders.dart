import 'package:injectable/injectable.dart';

import '../../activities/models/activity.dart';
import '../models/reminder.dart';
import '../models/reminder_settings.dart';
import '../repository/reminders_repository.dart';

/// Makes the scheduled reminders match the activities and the settings. With
/// the reminders off, none is left.
@injectable
class ScheduleReminders {
  final RemindersRepository _remindersRepository;

  ScheduleReminders(this._remindersRepository);

  /// Returns what was scheduled, the closest first.
  Future<List<Reminder>> call({
    required List<Activity> activities,
    required ReminderSettings settings,
    required DateTime now,
    required ReminderMessage Function(Reminder reminder) describe,
  }) async {
    final reminders = settings.isOn
        ? planReminders(activities: activities, settings: settings, now: now)
        : const <Reminder>[];
    await _remindersRepository.replaceAll(reminders, describe: describe);
    return reminders;
  }
}
