import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/activities/use_cases/delete_activity.dart';
import 'package:semestrefacil/domain/activities/use_cases/watch_activities.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';
import 'package:semestrefacil/presentation/screens/activities/activities_bloc.dart';
import 'package:semestrefacil/presentation/screens/activities/activities_screen.dart';

import '../../fake_activities_repository.dart';
import '../../pump_screen.dart';

const _math = Discipline(id: 'math', name: 'Cálculo II', colorIndex: 0);
const _database = Discipline(id: 'db', name: 'Banco de Dados', colorIndex: 1);
const _history = Discipline(id: 'history', name: 'História', colorIndex: 2);

Activity _activity(
  Discipline discipline,
  ActivityType type,
  String title,
  DateTime date,
) {
  return Activity(
    id: title,
    discipline: discipline,
    type: type,
    title: title,
    date: date,
  );
}

final _activities = [
  _activity(_history, ActivityType.exam, 'Prova antiga', DateTime(2026, 11, 2)),
  _activity(_math, ActivityType.exam, 'Prova 2', DateTime(2026, 12, 20)),
  _activity(_math, ActivityType.exerciseList, 'Lista 3', DateTime(2026, 12, 7)),
  _activity(_database, ActivityType.exam, 'Prova SQL', DateTime(2026, 12, 1)),
  _activity(
    _database,
    ActivityType.assignment,
    'Modelagem',
    DateTime(2026, 12, 8),
  ),
];

void main() {
  late FakeActivitiesRepository repository;

  Future<ActivitiesBloc> pumpActivities(
    WidgetTester tester, {
    List<Activity>? activities,
    bool fails = false,
  }) async {
    repository = FakeActivitiesRepository(
      activities ?? _activities,
      fails: fails,
    );
    final bloc = ActivitiesBloc(
      WatchActivities(repository),
      DeleteActivity(repository),
      // Late at night, so a count in hours instead of days would be off by one.
      now: () => DateTime(2026, 11, 30, 23, 30),
    )..init();
    addTearDown(bloc.close);
    await pumpScreen(
      tester,
      BlocProvider.value(value: bloc, child: const ActivitiesScreen()),
    );
    return bloc;
  }

  Future<void> chooseDelete(WidgetTester tester, String title) async {
    final menu = find.byTooltip('Opções de $title');
    await tester.ensureVisible(menu);
    await tester.pumpAndSettle();
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
  }

  testWidgets('groups by discipline, the most urgent first', (tester) async {
    final bloc = await pumpActivities(tester);

    final groups = bloc.state.groups;
    expect(groups.map((group) => group.discipline.id), [
      'db',
      'math',
      'history',
    ]);
    expect(groups[1].upcoming.map((activity) => activity.title), [
      'Lista 3',
      'Prova 2',
    ]);
    expect(groups[2].past.single.title, 'Prova antiga');
  });

  testWidgets('the board counts the next 7 days and shows what comes first', (
    tester,
  ) async {
    await pumpActivities(tester);

    // Dec 1 and Dec 7. Dec 8 is already 8 days away.
    expect(find.text('2 atividades'), findsOneWidget);
    expect(find.text('A seguir · Banco de Dados'), findsOneWidget);
    // On the board and on its tile.
    expect(find.text('Amanhã'), findsNWidgets(2));
  });

  testWidgets('filters exams and tasks', (tester) async {
    await pumpActivities(tester);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Trabalhos e listas'));
    await tester.pumpAndSettle();
    expect(find.text('Modelagem'), findsOneWidget);
    expect(find.text('Prova 2', skipOffstage: false), findsNothing);
    // Only has exams.
    expect(find.text('História', skipOffstage: false), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Provas'));
    await tester.pumpAndSettle();
    expect(find.text('Modelagem', skipOffstage: false), findsNothing);
  });

  testWidgets('says when nothing matches the filter', (tester) async {
    await pumpActivities(
      tester,
      activities: [
        _activity(_math, ActivityType.exam, 'Prova', DateTime(2026, 12, 20)),
      ],
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'Trabalhos e listas'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhum trabalho ou lista por enquanto.'), findsOneWidget);
  });

  testWidgets('tapping a discipline hides and shows its activities', (
    tester,
  ) async {
    await pumpActivities(tester);

    await tester.tap(find.text('Banco de Dados'));
    await tester.pumpAndSettle();
    expect(find.text('Modelagem'), findsNothing);
    expect(find.text('2 pela frente'), findsOneWidget);

    await tester.tap(find.text('Banco de Dados'));
    await tester.pumpAndSettle();
    expect(find.text('Modelagem'), findsOneWidget);
  });

  testWidgets('invites to add a syllabus when there is nothing', (
    tester,
  ) async {
    await pumpActivities(tester, activities: []);

    expect(find.text('Nenhuma atividade ainda'), findsOneWidget);
    expect(
      find.widgetWithText(ElevatedButton, 'Adicionar plano de ensino'),
      findsOneWidget,
    );
  });

  testWidgets('recovers from an error', (tester) async {
    await pumpActivities(tester, fails: true);
    expect(find.text('Algo deu errado. Tente novamente.'), findsOneWidget);

    repository.fails = false;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Banco de Dados'), findsOneWidget);
  });

  testWidgets('deletes an activity once confirmed', (tester) async {
    await pumpActivities(tester);

    await chooseDelete(tester, 'Modelagem');
    expect(find.text('Excluir atividade?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
    await tester.pumpAndSettle();

    expect(find.text('Modelagem'), findsNothing);
    expect(find.text('Atividade excluída.'), findsOneWidget);
    expect(repository.activities, hasLength(_activities.length - 1));
  });

  testWidgets('keeps the activity when the deletion is canceled', (
    tester,
  ) async {
    await pumpActivities(tester);

    await chooseDelete(tester, 'Modelagem');
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Modelagem'), findsOneWidget);
    expect(repository.activities, hasLength(_activities.length));
  });

  testWidgets('warns when the deletion fails', (tester) async {
    await pumpActivities(tester);
    repository.fails = true;

    await chooseDelete(tester, 'Modelagem');
    await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
    await tester.pumpAndSettle();

    expect(find.text('Algo deu errado. Tente novamente.'), findsOneWidget);
    expect(find.text('Modelagem'), findsOneWidget);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    useSmallScreenWithLargeText(tester);
    await pumpActivities(tester);

    await tester.scrollUntilVisible(
      find.text('Prova antiga'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(tester.takeException(), isNull);
  });
}
