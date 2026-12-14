import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';
import 'package:semestrefacil/domain/reminders/models/reminder.dart';
import 'package:semestrefacil/domain/reminders/models/reminder_settings.dart';

Activity _activity(String title, DateTime date) => Activity(
  id: title,
  discipline: const Discipline(id: '1', name: 'Cálculo I', colorIndex: 0),
  type: ActivityType.exam,
  title: title,
  date: date,
);

void main() {
  List<String> plan(
    List<Activity> activities, {
    ReminderSettings settings = const ReminderSettings(),
    required DateTime now,
  }) => [
    for (final reminder in planReminders(
      activities: activities,
      settings: settings,
      now: now,
    ))
      '${reminder.time} ${reminder.leadDays} ${reminder.activity.title}',
  ];

  test('reminds a week before and the day before, at eight', () {
    expect(
      plan([
        _activity('Prova 1', DateTime(2027, 3, 3)),
      ], now: DateTime(2026, 12, 14)),
      [
        '2027-02-24 08:00:00.000 7 Prova 1',
        '2027-03-02 08:00:00.000 1 Prova 1',
      ],
    );
  });

  test('puts the closest reminder first, whatever the activity', () {
    expect(
      plan([
        _activity('Prova 2', DateTime(2027, 1, 10)),
        _activity('Prova 1', DateTime(2027, 1, 5)),
      ], now: DateTime(2026, 12, 14)),
      [
        '2026-12-29 08:00:00.000 7 Prova 1',
        '2027-01-03 08:00:00.000 7 Prova 2',
        '2027-01-04 08:00:00.000 1 Prova 1',
        '2027-01-09 08:00:00.000 1 Prova 2',
      ],
    );
  });

  test('leaves out the reminders whose time has passed', () {
    final activities = [
      _activity('Ontem', DateTime(2026, 12, 13)),
      _activity('Amanhã', DateTime(2026, 12, 15)),
      _activity('Em 7 dias', DateTime(2026, 12, 21)),
    ];

    expect(plan(activities, now: DateTime(2026, 12, 14, 7, 59)), [
      '2026-12-14 08:00:00.000 1 Amanhã',
      '2026-12-14 08:00:00.000 7 Em 7 dias',
      '2026-12-20 08:00:00.000 1 Em 7 dias',
    ]);
    expect(plan(activities, now: DateTime(2026, 12, 14, 8)), [
      '2026-12-20 08:00:00.000 1 Em 7 dias',
    ]);
  });

  test('follows the chosen days and time', () {
    expect(
      plan(
        [_activity('Prova 1', DateTime(2026, 12, 20))],
        settings: const ReminderSettings(
          leadDays: {3, 0},
          minuteOfDay: 18 * 60 + 30,
        ),
        now: DateTime(2026, 12, 14),
      ),
      [
        '2026-12-17 18:30:00.000 3 Prova 1',
        '2026-12-20 18:30:00.000 0 Prova 1',
      ],
    );
  });

  test('keeps the closest ones when there are too many for Android', () {
    final plan = planReminders(
      activities: [
        for (var day = 0; day < 300; day++)
          _activity('$day', DateTime(2027, 1, 10 + day)),
      ],
      settings: const ReminderSettings(),
      now: DateTime(2026, 12, 14),
    );

    expect(plan, hasLength(maxReminders));
    expect(plan.first.activity.title, '0');
  });
}
