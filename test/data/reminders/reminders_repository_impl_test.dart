import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/data/reminders/datasource/notifications_datasource.dart';
import 'package:semestrefacil/data/reminders/datasource/reminder_settings_local_datasource.dart';
import 'package:semestrefacil/data/reminders/repository/reminders_repository_impl.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';
import 'package:semestrefacil/domain/reminders/models/reminder.dart';
import 'package:semestrefacil/domain/reminders/models/reminder_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fake_notifications_datasource.dart';

Reminder _reminder(String activityId, int leadDays) => Reminder(
  activity: Activity(
    id: activityId,
    discipline: const Discipline(id: '1', name: 'Cálculo I', colorIndex: 0),
    type: ActivityType.exam,
    title: 'Prova $activityId',
    date: DateTime(2027, 3, 10),
  ),
  leadDays: leadDays,
  time: DateTime(2027, 3, 10 - leadDays, 8),
);

void main() {
  late FakeNotificationsDataSource notifications;

  setUp(() => notifications = FakeNotificationsDataSource());

  Future<RemindersRepositoryImpl> open([
    NotificationsDataSource? source,
  ]) async => RemindersRepositoryImpl(
    ReminderSettingsLocalDataSource(await SharedPreferences.getInstance()),
    source ?? notifications,
  );

  test('starts undecided, with the default days and time', () async {
    SharedPreferences.setMockInitialValues({});

    final settings = (await open()).getSettings();

    expect(settings.status, ReminderStatus.undecided);
    expect(settings.leadDays, {7, 1});
    expect(settings.minuteOfDay, 8 * 60);
  });

  test('keeps the settings after a restart', () async {
    SharedPreferences.setMockInitialValues({});
    await (await open()).saveSettings(
      const ReminderSettings(
        status: ReminderStatus.on,
        leadDays: {3, 0},
        minuteOfDay: 1110,
      ),
    );

    final settings = (await open()).getSettings();

    expect(settings.isOn, isTrue);
    expect(settings.leadDays, {3, 0});
    expect(settings.minuteOfDay, 1110);
  });

  test('falls back to the defaults on values it does not know', () async {
    SharedPreferences.setMockInitialValues({
      'reminders_status': 'sometimes',
      'reminders_lead_days': ['soon'],
    });

    final settings = (await open()).getSettings();

    expect(settings.status, ReminderStatus.undecided);
    expect(settings.leadDays, {7, 1});
  });

  test('replaces what was scheduled, with an id for each reminder', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = await open();
    ReminderMessage describe(Reminder reminder) => ReminderMessage(
      title: '${reminder.leadDays}: ${reminder.activity.title}',
      body: reminder.activity.discipline.name,
    );
    await repository.replaceAll([
      _reminder('1', 7),
      _reminder('1', 1),
      _reminder('11', 7),
    ], describe: describe);
    final ids = {for (final one in notifications.scheduled) one.id};
    expect(ids, hasLength(3));

    await repository.replaceAll([_reminder('11', 7)], describe: describe);

    final only = notifications.scheduled.single;
    expect(only.title, '7: Prova 11');
    expect(only.body, 'Cálculo I');
    expect(only.time, DateTime(2027, 3, 3, 8));
    // The same reminder keeps its id from one plan to the next.
    expect(ids, contains(only.id));
  });
}
