import 'package:semestrefacil/domain/reminders/models/reminder.dart';
import 'package:semestrefacil/domain/reminders/models/reminder_settings.dart';
import 'package:semestrefacil/domain/reminders/repository/reminders_repository.dart';

class FakeRemindersRepository implements RemindersRepository {
  ReminderSettings settings;

  /// What the phone says about notifications.
  bool allowed;

  /// What the student answers when Android asks.
  bool grants;

  /// Makes scheduling fail.
  bool fails = false;

  var permissionRequests = 0;
  var phoneSettingsOpened = 0;

  /// The title and the time of every reminder scheduled, as of the last run.
  var scheduled = <({String title, String body, DateTime time})>[];
  var runs = 0;

  /// Held by each run until it completes, to overlap changes with it.
  Future<void>? delay;

  FakeRemindersRepository({
    this.settings = const ReminderSettings(),
    this.allowed = true,
    this.grants = true,
  });

  @override
  ReminderSettings getSettings() => settings;

  @override
  Future<void> saveSettings(ReminderSettings settings) async =>
      this.settings = settings;

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allowed = grants;
  }

  @override
  Future<void> openPhoneSettings() async => phoneSettingsOpened++;

  @override
  Future<void> replaceAll(
    List<Reminder> reminders, {
    required ReminderMessage Function(Reminder reminder) describe,
  }) async {
    runs++;
    await delay;
    if (fails) throw Exception('unavailable');
    scheduled = [
      for (final reminder in reminders)
        (
          title: describe(reminder).title,
          body: describe(reminder).body,
          time: reminder.time,
        ),
    ];
  }
}
