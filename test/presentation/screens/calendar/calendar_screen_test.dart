import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/activities/use_cases/watch_activities.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';
import 'package:semestrefacil/presentation/screens/calendar/calendar_bloc.dart';
import 'package:semestrefacil/presentation/screens/calendar/calendar_screen.dart';

import '../../fake_activities_repository.dart';
import '../../pump_screen.dart';

const _math = Discipline(id: 'math', name: 'Cálculo II', colorIndex: 0);
const _database = Discipline(id: 'db', name: 'Banco de Dados', colorIndex: 1);

Activity _activity(Discipline discipline, String title, DateTime date) {
  return Activity(
    id: title,
    discipline: discipline,
    type: ActivityType.exam,
    title: title,
    date: date,
  );
}

final _activities = [
  _activity(_math, 'Prova 2', DateTime(2026, 12, 20)),
  _activity(_database, 'Prova SQL', DateTime(2026, 12, 9)),
  _activity(_math, 'Prova de janeiro', DateTime(2027, 1, 15)),
];

void main() {
  Future<CalendarBloc> pumpCalendar(
    WidgetTester tester, {
    List<Activity>? activities,
    bool fails = false,
    DateTime Function()? now,
  }) async {
    final repository = FakeActivitiesRepository(
      activities ?? _activities,
      fails: fails,
    );
    final bloc = CalendarBloc(
      WatchActivities(repository),
      now: now ?? () => DateTime(2026, 12, 1, 23, 30),
    )..init();
    addTearDown(bloc.close);
    await pumpScreen(
      tester,
      BlocProvider.value(value: bloc, child: const CalendarScreen()),
    );
    await tester.pumpAndSettle();
    return bloc;
  }

  testWidgets('opens on the current month with everything due in it', (
    tester,
  ) async {
    await pumpCalendar(tester);

    expect(find.text('Dezembro de 2026'), findsOneWidget);
    expect(find.text('Prova SQL'), findsOneWidget);
    expect(find.text('Prova 2'), findsOneWidget);
    expect(find.text('Prova de janeiro'), findsNothing);
    expect(find.text('Voltar para hoje'), findsNothing);
  });

  testWidgets('a day lists only what is due on it, and again the month', (
    tester,
  ) async {
    await pumpCalendar(tester);

    await tester.tap(find.byKey(ValueKey(DateTime(2026, 12, 9))));
    await tester.pumpAndSettle();
    expect(find.text('Quarta-feira, 9 de dezembro'), findsOneWidget);
    expect(find.text('Prova SQL'), findsOneWidget);
    expect(find.text('Prova 2'), findsNothing);

    await tester.tap(find.byKey(ValueKey(DateTime(2026, 12, 9))));
    await tester.pumpAndSettle();
    expect(find.text('Prova 2'), findsOneWidget);
  });

  testWidgets('says how far each activity is from today', (tester) async {
    await pumpCalendar(
      tester,
      activities: [
        _activity(_math, 'Prova de hoje', DateTime(2026, 12, 1)),
        _activity(_math, 'Prova de amanhã', DateTime(2026, 12, 2)),
        _activity(_database, 'Prova SQL', DateTime(2026, 12, 9)),
        _activity(_database, 'Prova de novembro', DateTime(2026, 11, 20)),
      ],
    );

    expect(find.text('Hoje'), findsOneWidget);
    expect(find.text('Amanhã'), findsOneWidget);
    expect(find.text('Em 8 dias'), findsOneWidget);

    await tester.tap(find.byTooltip('Mês anterior'));
    await tester.pumpAndSettle();
    expect(find.text('Já passou'), findsOneWidget);
  });

  testWidgets('counts from the new day when the app comes back', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 1, 23, 30);
    await pumpCalendar(
      tester,
      now: () => now,
      activities: [
        _activity(_math, 'Prova de hoje', DateTime(2026, 12, 1)),
        _activity(_math, 'Prova de amanhã', DateTime(2026, 12, 2)),
      ],
    );
    expect(find.text('Amanhã'), findsOneWidget);

    now = DateTime(2026, 12, 2, 0, 10);
    await leaveAndReturn(tester);

    expect(find.text('Amanhã'), findsNothing);
    expect(find.text('Já passou'), findsOneWidget);
    expect(find.text('Hoje'), findsOneWidget);
  });

  testWidgets('says when a day has nothing', (tester) async {
    await pumpCalendar(tester);

    await tester.tap(find.byKey(ValueKey(DateTime(2026, 12, 10))));
    await tester.pumpAndSettle();

    expect(find.text('Nada marcado neste dia.'), findsOneWidget);
  });

  testWidgets('walks across the year and back to today', (tester) async {
    await pumpCalendar(tester);

    await tester.tap(find.byTooltip('Próximo mês'));
    await tester.pumpAndSettle();
    expect(find.text('Janeiro de 2027'), findsOneWidget);
    expect(find.text('Prova de janeiro'), findsOneWidget);

    await tester.tap(find.text('Voltar para hoje'));
    await tester.pumpAndSettle();
    expect(find.text('Dezembro de 2026'), findsOneWidget);

    await tester.tap(find.byTooltip('Mês anterior'));
    await tester.pumpAndSettle();
    expect(find.text('Novembro de 2026'), findsOneWidget);
    expect(find.text('Nada marcado neste mês.'), findsOneWidget);
  });

  testWidgets('puts the first day of the month under its weekday', (
    tester,
  ) async {
    await pumpCalendar(tester);

    // December 1st, 2026 is a Tuesday: the 6th is the next Sunday.
    final tuesday = tester.getCenter(
      find.byKey(ValueKey(DateTime(2026, 12, 1))),
    );
    final sunday = tester.getCenter(
      find.byKey(ValueKey(DateTime(2026, 12, 6))),
    );
    final nextTuesday = tester.getCenter(
      find.byKey(ValueKey(DateTime(2026, 12, 8))),
    );
    expect(nextTuesday.dx, tuesday.dx);
    expect(sunday.dy, nextTuesday.dy);
    expect(sunday.dx, lessThan(nextTuesday.dx));
  });

  testWidgets('reads each day with its count', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpCalendar(tester);

    expect(find.bySemanticsLabel('9 de dezembro, 1 atividade'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('offers a retry after a failure', (tester) async {
    await pumpCalendar(tester, fails: true);

    expect(find.text('Tentar novamente'), findsOneWidget);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    useSmallScreenWithLargeText(tester);
    await pumpCalendar(tester);

    expect(tester.takeException(), isNull);
  });
}
