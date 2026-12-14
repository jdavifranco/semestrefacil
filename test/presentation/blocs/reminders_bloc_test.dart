import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';
import 'package:semestrefacil/domain/reminders/models/reminder.dart';
import 'package:semestrefacil/domain/reminders/models/reminder_settings.dart';
import 'package:semestrefacil/presentation/blocs/reminders_bloc/reminders_bloc.dart';

import '../fake_activities_repository.dart';
import '../fake_reminders_repository.dart';
import '../reminders_bloc_of.dart';

const _calculus = Discipline(id: '1', name: 'Cálculo I', colorIndex: 0);

final _exam = Activity(
  id: '1',
  discipline: _calculus,
  type: ActivityType.exam,
  title: 'Prova 1',
  date: DateTime(2026, 12, 25),
);

ReminderMessage _describe(Reminder reminder) => ReminderMessage(
  title: '${reminder.activity.title} in ${reminder.leadDays}',
  body: '',
);

void main() {
  late FakeRemindersRepository reminders;
  late FakeActivitiesRepository activities;

  RemindersBloc start({
    ReminderStatus status = ReminderStatus.on,
    bool allowed = true,
    bool grants = true,
  }) {
    reminders = FakeRemindersRepository(
      settings: ReminderSettings(status: status),
      allowed: allowed,
      grants: grants,
    );
    activities = FakeActivitiesRepository([_exam]);
    final bloc = remindersBlocOf(
      reminders,
      activities,
      now: () => DateTime(2026, 12, 14),
    );
    addTearDown(bloc.close);
    return bloc..start(_describe);
  }

  List<String> scheduled() => [
    for (final one in reminders.scheduled) one.title,
  ];

  test('schedules the saved activities when the app opens', () async {
    final bloc = start();
    await pumpEventQueue();

    expect(scheduled(), ['Prova 1 in 7', 'Prova 1 in 1']);
    expect(bloc.state.scheduled.first.time, DateTime(2026, 12, 18, 8));
  });

  test('follows every change to the activities', () async {
    start();
    await pumpEventQueue();

    await activities.addActivity(
      discipline: _calculus,
      type: ActivityType.exam,
      title: 'Prova 2',
      date: DateTime(2027, 1, 20),
    );
    await pumpEventQueue();
    expect(scheduled(), hasLength(4));

    await activities.deleteActivity('1');
    await pumpEventQueue();
    expect(scheduled(), ['Prova 2 in 7', 'Prova 2 in 1']);
  });

  test('sends nothing while the student has not decided', () async {
    final bloc = start(status: ReminderStatus.undecided);
    await pumpEventQueue();

    expect(scheduled(), isEmpty);
    expect(bloc.state.isUndecided, isTrue);
    expect(reminders.permissionRequests, 0);
  });

  test('turning on asks for the permission and schedules', () async {
    final bloc = start(status: ReminderStatus.undecided, allowed: false);
    await pumpEventQueue();

    await bloc.turnOn();

    expect(reminders.permissionRequests, 1);
    expect(reminders.settings.isOn, isTrue);
    expect(bloc.state.isBlocked, isFalse);
    expect(scheduled(), hasLength(2));
  });

  test('a refusal shows as blocked until the phone allows it', () async {
    final bloc = start(
      status: ReminderStatus.undecided,
      allowed: false,
      grants: false,
    );
    await pumpEventQueue();

    await bloc.turnOn();
    expect(bloc.state.isBlocked, isTrue);

    reminders.allowed = true;
    await bloc.refresh();
    expect(bloc.state.isBlocked, isFalse);
    expect(scheduled(), hasLength(2));
  });

  test('turning off removes what was scheduled', () async {
    final bloc = start();
    await pumpEventQueue();

    await bloc.turnOff();

    expect(scheduled(), isEmpty);
    expect(reminders.settings.status, ReminderStatus.off);
  });

  test('changes the days and the time, but keeps at least one day', () async {
    final bloc = start();
    await pumpEventQueue();

    await bloc.toggleLeadDays(7);
    await bloc.changeTime(18 * 60);
    expect(reminders.scheduled.single.time, DateTime(2026, 12, 24, 18));

    await bloc.toggleLeadDays(1);
    expect(bloc.state.settings.leadDays, {1});
  });

  test('a change during a run ends up scheduled', () async {
    final bloc = start();
    await pumpEventQueue();
    final gate = Completer<void>();
    reminders
      ..delay = gate.future
      ..runs = 0;

    unawaited(bloc.changeTime(18 * 60));
    await pumpEventQueue();
    unawaited(bloc.toggleLeadDays(7));
    unawaited(bloc.toggleLeadDays(0));
    await pumpEventQueue();
    expect(reminders.runs, 1);

    gate.complete();
    await pumpEventQueue();
    expect(scheduled(), ['Prova 1 in 1', 'Prova 1 in 0']);
    // The two changes share one run.
    expect(reminders.runs, 2);
  });

  test('says when scheduling fails, and recovers', () async {
    final bloc = start();
    await pumpEventQueue();
    reminders.fails = true;

    await bloc.refresh();
    expect(bloc.state.hasError, isTrue);

    reminders.fails = false;
    await bloc.refresh();
    expect(bloc.state.hasError, isFalse);
  });
}
