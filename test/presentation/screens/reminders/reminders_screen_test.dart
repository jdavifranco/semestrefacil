import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';
import 'package:semestrefacil/domain/reminders/models/reminder_settings.dart';
import 'package:semestrefacil/presentation/screens/reminders/reminders_screen.dart';
import 'package:semestrefacil/presentation/widgets/reminders_keeper.dart';

import '../../fake_activities_repository.dart';
import '../../fake_reminders_repository.dart';
import '../../pump_screen.dart';
import '../../reminders_bloc_of.dart';

void main() {
  late FakeRemindersRepository repository;

  Future<void> pumpReminders(
    WidgetTester tester, {
    ReminderStatus status = ReminderStatus.on,
    bool allowed = true,
  }) async {
    repository = FakeRemindersRepository(
      settings: ReminderSettings(status: status),
      allowed: allowed,
    );
    final bloc = remindersBlocOf(
      repository,
      FakeActivitiesRepository([
        Activity(
          id: '1',
          discipline: const Discipline(
            id: '1',
            name: 'Cálculo I',
            colorIndex: 0,
          ),
          type: ActivityType.seminar,
          title: 'Seminário 1',
          date: DateTime(2026, 12, 25),
        ),
      ]),
      now: () => DateTime(2026, 12, 14),
    );
    addTearDown(bloc.close);
    await pumpScreen(
      tester,
      BlocProvider.value(
        value: bloc,
        child: const RemindersKeeper(child: RemindersScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('off, shows only the switch, and turning on schedules', (
    tester,
  ) async {
    await pumpReminders(tester, status: ReminderStatus.off);
    expect(find.text('Quando avisar'), findsNothing);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.text('Quando avisar'), findsOneWidget);
    expect(repository.scheduled.map((one) => one.title), [
      'Em 7 dias: Seminário 1',
      'Amanhã: Seminário 1',
    ]);
    expect(repository.scheduled.first.body, 'Seminário · Cálculo I');
  });

  testWidgets('tells the next reminder', (tester) async {
    await pumpReminders(tester);

    expect(
      find.textContaining('Próximo lembrete: Seminário 1, sex., 18 de dez'),
      findsOneWidget,
    );
  });

  testWidgets('chooses the days, always at least one', (tester) async {
    await pumpReminders(tester);

    await tester.tap(find.text('Uma semana antes'));
    await tester.pumpAndSettle();
    expect(repository.settings.leadDays, {1});

    await tester.tap(find.text('Na véspera'));
    await tester.pumpAndSettle();
    expect(repository.settings.leadDays, {1});

    await tester.tap(find.text('3 dias antes'));
    await tester.pumpAndSettle();
    expect(repository.settings.leadDays, {1, 3});
  });

  testWidgets('opens the clock on the current time', (tester) async {
    await pumpReminders(tester);

    await tester.tap(find.text('Horário'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(repository.settings.minuteOfDay, 8 * 60);
  });

  testWidgets('blocked by the phone, leads to its settings', (tester) async {
    await pumpReminders(tester, allowed: false);
    expect(find.text('Os lembretes estão bloqueados'), findsOneWidget);
    expect(find.textContaining('Próximo lembrete'), findsNothing);

    await tester.tap(find.text('Abrir configurações'));
    await tester.pumpAndSettle();
    expect(repository.phoneSettingsOpened, 1);

    // Allowed there, and back to the app.
    repository.allowed = true;
    await leaveAndReturn(tester);
    expect(find.text('Os lembretes estão bloqueados'), findsNothing);
  });

  testWidgets('says when the reminders could not be scheduled', (tester) async {
    await pumpReminders(tester);
    repository.fails = true;

    await tester.tap(find.text('No dia'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Não foi possível agendar os lembretes'),
      findsOneWidget,
    );
  });

  testWidgets('fits a small screen with large text', (tester) async {
    useSmallScreenWithLargeText(tester);
    await pumpReminders(tester, allowed: false);

    expect(tester.takeException(), isNull);
  });
}
