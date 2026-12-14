import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/activities/use_cases/delete_activity.dart';
import 'package:semestrefacil/domain/activities/use_cases/watch_activities.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';
import 'package:semestrefacil/domain/reminders/models/reminder_settings.dart';
import 'package:semestrefacil/presentation/screens/activities/activities_bloc.dart';
import 'package:semestrefacil/presentation/screens/activities/activities_screen.dart';

import '../../fake_activities_repository.dart';
import '../../fake_reminders_repository.dart';
import '../../pump_screen.dart';
import '../../reminders_bloc_of.dart';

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
  late FakeRemindersRepository reminders;

  Future<ActivitiesBloc> pumpActivities(
    WidgetTester tester, {
    List<Activity>? activities,
    bool fails = false,
    DateTime Function()? now,
    ReminderStatus reminderStatus = ReminderStatus.off,
    bool remindersAllowed = true,
  }) async {
    repository = FakeActivitiesRepository(
      activities ?? _activities,
      fails: fails,
    );
    final bloc = ActivitiesBloc(
      WatchActivities(repository),
      DeleteActivity(repository),
      // Late at night, so a count in hours instead of days would be off by one.
      now: now ?? () => DateTime(2026, 11, 30, 23, 30),
    )..init();
    addTearDown(bloc.close);
    reminders = FakeRemindersRepository(
      settings: ReminderSettings(status: reminderStatus),
      allowed: remindersAllowed,
      grants: remindersAllowed,
    );
    final remindersBloc = remindersBlocOf(reminders, repository);
    addTearDown(remindersBloc.close);
    await remindersBloc.refresh();
    await pumpScreen(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          BlocProvider.value(value: remindersBloc),
        ],
        child: const ActivitiesScreen(),
      ),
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

  Future<void> chooseDiscipline(WidgetTester tester, String name) async {
    final chip = find.byTooltip('Filtrar por disciplina', skipOffstage: false);
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, name));
    await tester.pumpAndSettle();
  }

  testWidgets('groups by discipline, the most urgent first', (tester) async {
    final bloc = await pumpActivities(tester);
    // Adding a syllabus is on the disciplines tab.
    expect(find.byTooltip('Adicionar plano de ensino'), findsNothing);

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

  testWidgets('offers reminders until the student decides', (tester) async {
    await pumpActivities(tester, reminderStatus: ReminderStatus.undecided);
    expect(
      find.text('Quer receber lembretes das provas e entregas?'),
      findsOneWidget,
    );

    await tester.tap(find.text('Ativar lembretes'));
    await tester.pumpAndSettle();

    expect(reminders.settings.isOn, isTrue);
    expect(reminders.permissionRequests, 1);
    expect(find.text('Ativar lembretes'), findsNothing);
  });

  testWidgets('takes a no to reminders without asking for the permission', (
    tester,
  ) async {
    await pumpActivities(tester, reminderStatus: ReminderStatus.undecided);

    await tester.tap(find.text('Agora não'));
    await tester.pumpAndSettle();

    expect(reminders.settings.status, ReminderStatus.off);
    expect(reminders.permissionRequests, 0);
    expect(find.text('Agora não'), findsNothing);
  });

  testWidgets('warns when the phone blocks the reminders', (tester) async {
    await pumpActivities(
      tester,
      reminderStatus: ReminderStatus.on,
      remindersAllowed: false,
    );

    await tester.tap(find.text('Abrir configurações'));
    await tester.pumpAndSettle();

    expect(reminders.phoneSettingsOpened, 1);
  });

  testWidgets('filters exams and tasks', (tester) async {
    await pumpActivities(tester);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Trabalhos e outros'));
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

    await tester.tap(find.widgetWithText(ChoiceChip, 'Trabalhos e outros'));
    await tester.pumpAndSettle();

    expect(find.text('Nada além de provas por enquanto.'), findsOneWidget);
  });

  testWidgets('narrows the list to one discipline, along with the type', (
    tester,
  ) async {
    final bloc = await pumpActivities(tester);

    await chooseDiscipline(tester, 'Cálculo II');
    expect(bloc.state.groups.map((group) => group.discipline.id), ['math']);
    expect(find.text('Lista 3'), findsOneWidget);
    expect(find.text('Modelagem', skipOffstage: false), findsNothing);
    // The chip shows which discipline the list is narrowed to.
    expect(find.widgetWithText(ChoiceChip, 'Cálculo II'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Provas'));
    await tester.pumpAndSettle();
    expect(find.text('Prova 2'), findsOneWidget);
    expect(find.text('Lista 3', skipOffstage: false), findsNothing);

    // Back to every discipline, still only exams.
    await chooseDiscipline(tester, 'Todas as disciplinas');
    expect(bloc.state.groups.map((group) => group.discipline.id), [
      'db',
      'math',
      'history',
    ]);
    expect(find.text('Lista 3', skipOffstage: false), findsNothing);
  });

  testWidgets('offers the disciplines that have activities, by name', (
    tester,
  ) async {
    const algebra = Discipline(
      id: 'algebra',
      name: 'Álgebra Linear',
      colorIndex: 3,
    );
    final bloc = await pumpActivities(
      tester,
      activities: [
        ..._activities,
        _activity(
          algebra,
          ActivityType.exam,
          'Matrizes',
          DateTime(2026, 12, 4),
        ),
      ],
    );

    // Accents don't push a name to the end.
    expect(bloc.state.disciplines.map((discipline) => discipline.name), [
      'Álgebra Linear',
      'Banco de Dados',
      'Cálculo II',
      'História',
    ]);
  });

  testWidgets('shows every discipline again once the chosen one is emptied', (
    tester,
  ) async {
    final bloc = await pumpActivities(tester);
    await chooseDiscipline(tester, 'História');
    expect(bloc.state.groups.single.discipline.id, 'history');

    await repository.deleteActivity('Prova antiga');
    await tester.pumpAndSettle();

    expect(bloc.state.selectedDiscipline, isNull);
    expect(find.text('Todas as disciplinas'), findsOneWidget);
    expect(find.text('Modelagem', skipOffstage: false), findsOneWidget);
  });

  testWidgets('offers no discipline filter with a single discipline', (
    tester,
  ) async {
    await pumpActivities(
      tester,
      activities: [
        _activity(_math, ActivityType.exam, 'Prova', DateTime(2026, 12, 20)),
        _activity(
          _math,
          ActivityType.exerciseList,
          'Lista',
          DateTime(2026, 12, 10),
        ),
      ],
    );

    expect(find.byTooltip('Filtrar por disciplina'), findsNothing);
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

  testWidgets('welcomes and invites to add a syllabus when there is nothing', (
    tester,
  ) async {
    await pumpActivities(tester, activities: []);

    expect(find.text('Seu semestre em um só lugar'), findsOneWidget);
    expect(
      find.widgetWithText(ElevatedButton, 'Adicionar plano de ensino'),
      findsOneWidget,
    );
  });

  testWidgets('counts from the new day when the app comes back', (
    tester,
  ) async {
    var now = DateTime(2026, 11, 30, 23, 30);
    await pumpActivities(tester, now: () => now);
    // On the board and on its tile.
    expect(find.text('Amanhã'), findsNWidgets(2));

    now = DateTime(2026, 12, 1, 0, 10);
    await leaveAndReturn(tester);

    expect(find.text('Amanhã'), findsNothing);
    expect(find.text('Hoje'), findsNWidgets(2));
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

  testWidgets('a long discipline name fits the chip on a small screen', (
    tester,
  ) async {
    useSmallScreenWithLargeText(tester);
    const longName = 'Cálculo Diferencial e Integral I com Geometria Analítica';
    const calculus = Discipline(id: 'long', name: longName, colorIndex: 4);
    await pumpActivities(
      tester,
      activities: [
        ..._activities,
        _activity(calculus, ActivityType.exam, 'P1', DateTime(2026, 12, 3)),
      ],
    );

    await chooseDiscipline(tester, longName);

    expect(find.widgetWithText(ChoiceChip, longName), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
