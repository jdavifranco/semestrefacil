import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/activities/use_cases/add_activity.dart';
import 'package:semestrefacil/domain/activities/use_cases/get_activity.dart';
import 'package:semestrefacil/domain/activities/use_cases/update_activity.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';
import 'package:semestrefacil/domain/disciplines/use_cases/add_discipline.dart';
import 'package:semestrefacil/domain/disciplines/use_cases/get_disciplines.dart';
import 'package:semestrefacil/presentation/screens/activity_form/activity_form_bloc.dart';
import 'package:semestrefacil/presentation/screens/activity_form/activity_form_screen.dart';

import '../../fake_activities_repository.dart';
import '../../fake_disciplines_repository.dart';
import '../../pump_screen.dart';

const _math = Discipline(id: 'math', name: 'Cálculo II', colorIndex: 0);
const _database = Discipline(id: 'db', name: 'Banco de Dados', colorIndex: 1);

void main() {
  late FakeActivitiesRepository repository;
  late FakeDisciplinesRepository disciplines;

  Activity existing({DateTime? date}) => Activity(
    id: '1',
    discipline: _database,
    type: ActivityType.exam,
    title: 'Prova SQL',
    date: date ?? DateTime(2026, 12, 1),
  );

  Future<ActivityFormBloc> pumpForm(
    WidgetTester tester, {
    Activity? activity,
    String? activityId,
    List<Discipline> savedDisciplines = const [_math, _database],
  }) async {
    repository = FakeActivitiesRepository([?activity]);
    disciplines = FakeDisciplinesRepository(savedDisciplines);
    final bloc = ActivityFormBloc(
      GetDisciplines(disciplines),
      GetActivity(repository),
      AddActivity(repository),
      UpdateActivity(repository),
      AddDiscipline(disciplines),
      activityId: activityId ?? activity?.id,
    )..init();
    addTearDown(bloc.close);
    await pumpScreen(
      tester,
      BlocProvider.value(value: bloc, child: const ActivityFormScreen()),
    );
    await tester.pumpAndSettle();
    return bloc;
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
  }

  testWidgets('only flags what is missing after trying to save', (
    tester,
  ) async {
    await pumpForm(tester);
    expect(find.text('Nova atividade'), findsOneWidget);
    expect(find.text('Informe o título.'), findsNothing);

    await tester.enterText(find.byType(TextField), '   ');
    await save(tester);

    expect(find.text('Informe o título.'), findsOneWidget);
    expect(find.text('Escolha a disciplina.'), findsOneWidget);
    expect(find.text('Escolha a data.'), findsOneWidget);
    expect(repository.activities, isEmpty);
  });

  testWidgets('creates a discipline and picks it', (tester) async {
    final bloc = await pumpForm(tester, savedDisciplines: const []);
    expect(find.text('Crie uma disciplina primeiro'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Nova disciplina'));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    await tester.enterText(
      find.descendant(of: sheet, matching: find.byType(TextField)),
      'Redes de Computadores',
    );
    await tester.tap(find.text('Criar disciplina'));
    await tester.pumpAndSettle();

    expect(sheet, findsNothing);
    expect(find.text('Redes de Computadores'), findsOneWidget);
    expect(disciplines.disciplines.single.name, 'Redes de Computadores');

    expect(bloc.state.discipline?.name, 'Redes de Computadores');
  });

  testWidgets('will not create a discipline the student already has', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(find.widgetWithText(TextButton, 'Nova disciplina'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      'banco de dados',
    );
    await tester.pump();
    expect(
      find.text('Você já tem uma disciplina com esse nome.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Criar disciplina'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(disciplines.disciplines, hasLength(2));
  });

  testWidgets('starts an edit from the saved values', (tester) async {
    await pumpForm(tester, activity: existing());

    expect(find.text('Editar atividade'), findsOneWidget);
    expect(find.text('Prova SQL'), findsOneWidget);
    expect(find.text('Banco de Dados'), findsOneWidget);
    expect(find.text('terça-feira, 1 de dezembro de 2026'), findsOneWidget);
    expect(
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Prova')),
      isA<ChoiceChip>().having((chip) => chip.selected, 'selected', isTrue),
    );
  });

  testWidgets('opens the calendar on a date out of the usual range', (
    tester,
  ) async {
    await pumpForm(tester, activity: existing(date: DateTime(2015, 3, 9)));

    final date = find.textContaining('9 de março de 2015');
    await tester.ensureVisible(date);
    await tester.pumpAndSettle();
    await tester.tap(date);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  testWidgets('keeps the form and warns when saving fails', (tester) async {
    await pumpForm(tester, activity: existing());
    repository.fails = true;

    await tester.enterText(find.byType(TextField), 'Prova adiada');
    await save(tester);

    expect(find.text('Algo deu errado. Tente novamente.'), findsOneWidget);
    expect(find.text('Prova adiada'), findsOneWidget);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNotNull,
    );
  });

  testWidgets('the save button stays above the keyboard', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);

    await pumpForm(tester);

    final button = tester.getRect(find.byType(ElevatedButton));
    expect(button.bottom, lessThanOrEqualTo(500));
    // And the form ends where the bar starts.
    expect(
      tester.getRect(find.byType(ListView)).bottom,
      lessThanOrEqualTo(button.top),
    );
  });

  testWidgets('shows an error when the activity no longer exists', (
    tester,
  ) async {
    await pumpForm(tester, activityId: 'gone');

    expect(find.text('Algo deu errado. Tente novamente.'), findsOneWidget);
    expect(find.text('Salvar'), findsNothing);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    useSmallScreenWithLargeText(tester);
    await pumpForm(tester);

    await save(tester);

    expect(tester.takeException(), isNull);
  });
}
