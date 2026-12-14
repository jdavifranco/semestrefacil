import '../models/reminder.dart';
import '../models/reminder_settings.dart';

abstract class RemindersRepository {
  ReminderSettings getSettings();

  Future<void> saveSettings(ReminderSettings settings);

  /// Whether the phone lets the app show notifications.
  Future<bool> isAllowed();

  /// Asks the student, if the phone still allows asking. Returns whether the
  /// app can show notifications.
  Future<bool> requestPermission();

  /// Opens the phone's settings, the only way back after a refusal.
  Future<void> openPhoneSettings();

  /// Schedules [reminders] in place of the ones scheduled before.
  Future<void> replaceAll(
    List<Reminder> reminders, {
    required ReminderMessage Function(Reminder reminder) describe,
  });
}
