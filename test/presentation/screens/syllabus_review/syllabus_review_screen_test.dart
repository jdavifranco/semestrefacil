import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';
import 'package:semestrefacil/domain/disciplines/use_cases/get_disciplines.dart';
import 'package:semestrefacil/domain/syllabus/models/syllabus_draft.dart';
import 'package:semestrefacil/domain/syllabus/use_cases/save_syllabus_activities.dart';
import 'package:semestrefacil/presentation/screens/syllabus_review/syllabus_review_bloc.dart';
import 'package:semestrefacil/presentation/screens/syllabus_review/syllabus_review_screen.dart';

import '../../fake_activities_repository.dart';
import '../../fake_disciplines_repository.dart';
import '../../pump_screen.dart';

const _software = Discipline(
  id: 'es',
  name: 'Engenharia de Software I',
  colorIndex: 0,
);

final _draft = SyllabusDraft(
  disciplineName: 'Modelagem e Análise de Sistemas Lineares',
  activities: [
    SuggestedActivity(
      type: ActivityType.exam,
      title: 'Prova 1',
      date: DateTime(2026, 10, 2),
      otherDates: [DateTime(2026, 10, 12)],
    ),
    SuggestedActivity(
      type: ActivityType.exerciseList,
      title: 'Roteiro 1',
      date: DateTime(2026, 10, 20),
    ),
    SuggestedActivity(
      type: ActivityType.exam,
      title: 'Exame especial',
      date: DateTime(2026, 12, 18),
    ),
  ],
);

void main() {
  late FakeDisciplinesRepository disciplines;
  late FakeActivitiesRepository activities;
  int? popped;

  /// Opens the review from a home page, so saving can pop back to it.
  Future<SyllabusReviewBloc> pumpReview(
    WidgetTester tester, {
    SyllabusDraft? draft,
    bool savingFails = false,
  }) async {
    disciplines = FakeDisciplinesRepository(const [_software]);
    activities = FakeActivitiesRepository(const [], fails: savingFails);
    popped = null;
    final bloc = SyllabusReviewBloc(
      GetDisciplines(disciplines),
      SaveSyllabusActivities(disciplines, activities),
      draft: draft ?? _draft,
    )..init();
    addTearDown(bloc.close);

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () async =>
                  popped = await context.push<int>('/review'),
              child: const Text('review'),
            ),
          ),
        ),
        GoRoute(
          path: '/review',
          builder: (_, _) => BlocProvider.value(
            value: bloc,
            child: const SyllabusReviewScreen(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpRouter(tester, router);
    await tester.tap(find.text('review'));
    await tester.pumpAndSettle();
    return bloc;
  }

  /// Scrolls the list until [finder] shows, then taps it.
  Future<void> tapInList(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
  }

  ElevatedButton saveButton(WidgetTester tester) =>
      tester.widget(find.byType(ElevatedButton));

  testWidgets('lists what was found, all selected', (tester) async {
    await pumpReview(tester);

    expect(
      find.widgetWithText(
        TextField,
        'Modelagem e Análise de Sistemas Lineares',
      ),
      findsOneWidget,
    );
    expect(find.text('Prova 1'), findsOneWidget);
    expect(find.text('Prova · sex., 2 de out. de 2026'), findsOneWidget);
    expect(find.text('Lista · ter., 20 de out. de 2026'), findsOneWidget);
    expect(find.text('Selecionadas: 3 de 3'), findsOneWidget);
    expect(find.text('Salvar 3 atividades'), findsOneWidget);
  });

  testWidgets('warns when the syllabus gives two dates', (tester) async {
    await pumpReview(tester);

    expect(
      find.text('O plano também cita 12/10. Confira qual vale.'),
      findsOneWidget,
    );
  });

  testWidgets('saves only the selected ones, under a new discipline', (
    tester,
  ) async {
    await pumpReview(tester);

    await tapInList(tester, find.bySemanticsLabel('Incluir Exame especial'));
    expect(find.text('Selecionadas: 2 de 3'), findsOneWidget);

    await save(tester);

    expect(popped, 2);
    expect(
      find.text(
        '2 atividades salvas em Modelagem e Análise de Sistemas Lineares.',
      ),
      findsOneWidget,
    );
    expect(disciplines.disciplines.map((discipline) => discipline.name), [
      'Engenharia de Software I',
      'Modelagem e Análise de Sistemas Lineares',
    ]);
    expect(activities.activities.map((activity) => activity.title), [
      'Prova 1',
      'Roteiro 1',
    ]);
    expect(
      activities.activities.map((activity) => activity.discipline.name).toSet(),
      {'Modelagem e Análise de Sistemas Lineares'},
    );
  });

  testWidgets('joins a discipline the student already has', (tester) async {
    await pumpReview(tester);

    await tester.enterText(find.byType(TextField), 'engenharia de software i');
    await tester.pumpAndSettle();
    expect(find.textContaining('Você já tem essa disciplina'), findsOneWidget);

    await save(tester);

    expect(disciplines.disciplines, hasLength(1));
    expect(
      activities.activities.map((activity) => activity.discipline.id).toSet(),
      {_software.id},
    );
    expect(
      find.text('3 atividades salvas em Engenharia de Software I.'),
      findsOneWidget,
    );
  });

  testWidgets('needs a discipline name', (tester) async {
    await pumpReview(tester);

    await tester.enterText(find.byType(TextField), '  ');
    await save(tester);

    expect(find.text('Informe a disciplina.'), findsOneWidget);
    expect(popped, isNull);
    expect(activities.activities, isEmpty);
  });

  testWidgets('cannot save with nothing selected', (tester) async {
    await pumpReview(tester);

    for (final title in ['Prova 1', 'Roteiro 1', 'Exame especial']) {
      await tapInList(tester, find.bySemanticsLabel('Incluir $title'));
    }

    expect(find.text('Selecione uma atividade'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);
  });

  testWidgets('corrects an activity before saving', (tester) async {
    await pumpReview(tester);

    await tester.tap(find.byTooltip('Corrigir Prova 1'));
    await tester.pumpAndSettle();
    expect(find.text('Corrigir atividade'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Trabalho'));
    await tester.enterText(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      'Projeto 1',
    );
    await tester.tap(find.text('Pronto'));
    await tester.pumpAndSettle();

    expect(find.text('Projeto 1'), findsOneWidget);
    expect(find.text('Trabalho · sex., 2 de out. de 2026'), findsOneWidget);
    // Checked by the student: no more warning.
    expect(find.textContaining('O plano também cita'), findsNothing);

    await save(tester);
    expect(activities.activities.first.title, 'Projeto 1');
    expect(activities.activities.first.type, ActivityType.assignment);
  });

  testWidgets('a correction needs a title', (tester) async {
    await pumpReview(tester);

    await tester.tap(find.text('Roteiro 1'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      '',
    );
    await tester.tap(find.text('Pronto'));
    await tester.pumpAndSettle();

    expect(find.text('Informe o título.'), findsOneWidget);
    expect(find.text('Corrigir atividade'), findsOneWidget);
  });

  testWidgets('keeps the review and warns when saving fails', (tester) async {
    await pumpReview(tester, savingFails: true);

    await save(tester);

    expect(popped, isNull);
    expect(find.text('Algo deu errado. Tente novamente.'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNotNull);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    useSmallScreenWithLargeText(tester);
    await pumpReview(tester);
    expect(tester.takeException(), isNull);

    await tapInList(tester, find.byTooltip('Corrigir Prova 1'));
    expect(tester.takeException(), isNull);
  });
}
