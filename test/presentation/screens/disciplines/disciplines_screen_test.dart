import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/activities/use_cases/watch_activities.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';
import 'package:semestrefacil/domain/disciplines/use_cases/add_discipline.dart';
import 'package:semestrefacil/domain/disciplines/use_cases/delete_discipline.dart';
import 'package:semestrefacil/domain/disciplines/use_cases/update_discipline.dart';
import 'package:semestrefacil/domain/disciplines/use_cases/watch_disciplines.dart';
import 'package:semestrefacil/domain/photos/models/photo.dart';
import 'package:semestrefacil/domain/photos/use_cases/watch_photo_counts.dart';
import 'package:semestrefacil/presentation/screens/disciplines/disciplines_bloc.dart';
import 'package:semestrefacil/presentation/screens/disciplines/disciplines_screen.dart';
import 'package:semestrefacil/presentation/widgets/error_view.dart';

import '../../fake_activities_repository.dart';
import '../../fake_disciplines_repository.dart';
import '../../fake_photos_repository.dart';
import '../../pump_screen.dart';

const _math = Discipline(id: 'math', name: 'Cálculo II', colorIndex: 0);
const _software = Discipline(
  id: 'es',
  name: 'Engenharia de Software I',
  colorIndex: 1,
);

Activity _exam(Discipline discipline, String title) => Activity(
  id: title,
  discipline: discipline,
  type: ActivityType.exam,
  title: title,
  date: DateTime(2026, 10, 2),
);

void main() {
  late FakeDisciplinesRepository disciplines;

  Future<void> pumpDisciplines(
    WidgetTester tester, {
    List<Discipline> saved = const [_math, _software],
    bool loadingFails = false,
  }) async {
    disciplines = FakeDisciplinesRepository(saved, fails: loadingFails);
    final activities = FakeActivitiesRepository([
      _exam(_math, 'Prova 1'),
      _exam(_math, 'Prova 2'),
    ]);
    final bloc = DisciplinesBloc(
      WatchDisciplines(disciplines),
      WatchActivities(activities),
      WatchPhotoCounts(
        FakePhotosRepository([
          Photo(
            id: '1',
            disciplineId: _math.id,
            path: '/photos/1.jpg',
            date: DateTime(2026, 10, 2),
          ),
        ]),
      ),
      AddDiscipline(disciplines),
      UpdateDiscipline(disciplines),
      DeleteDiscipline(disciplines),
    )..init();
    addTearDown(bloc.close);
    await pumpScreen(
      tester,
      BlocProvider.value(value: bloc, child: const DisciplinesScreen()),
    );
    await tester.pumpAndSettle();
  }

  Finder sheetField() => find.descendant(
    of: find.byType(BottomSheet),
    matching: find.byType(TextField),
  );

  Future<void> openMenu(WidgetTester tester, String name, String item) async {
    await tester.tap(find.byTooltip('Opções de $name'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(item));
    await tester.pumpAndSettle();
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens the sheet for a discipline with only a name and a color.
  Future<void> createManually(WidgetTester tester) async {
    await tapAndSettle(tester, find.byType(FloatingActionButton));
    await tapAndSettle(tester, find.text('Criar sem plano de ensino'));
  }

  testWidgets('lists each discipline with how many activities it has', (
    tester,
  ) async {
    await pumpDisciplines(tester);

    expect(find.text('Cálculo II'), findsOneWidget);
    expect(find.text('2 atividades'), findsOneWidget);
    expect(find.text('Engenharia de Software I'), findsOneWidget);
    expect(find.text('Nenhuma atividade'), findsOneWidget);
    expect(find.text('1 foto'), findsOneWidget);
    expect(find.text('Fotos'), findsOneWidget);
  });

  testWidgets('warns that the photos go with the discipline', (tester) async {
    await pumpDisciplines(tester);

    await openMenu(tester, 'Cálculo II', 'Excluir');
    expect(
      find.textContaining('A foto dela também vai ser excluída.'),
      findsOneWidget,
    );
    await tapAndSettle(tester, find.text('Cancelar'));

    await openMenu(tester, 'Engenharia de Software I', 'Excluir');
    expect(find.textContaining('excluída'), findsNothing);
  });

  testWidgets('shows how to start when there are none', (tester) async {
    await pumpDisciplines(tester, saved: const []);

    expect(find.text('Nenhuma disciplina ainda'), findsOneWidget);
    expect(find.text('Adicionar plano de ensino'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('a new discipline comes from its syllabus or by hand', (
    tester,
  ) async {
    await pumpDisciplines(tester);

    await tapAndSettle(tester, find.byType(FloatingActionButton));

    expect(find.text('Importar o plano de ensino (PDF)'), findsOneWidget);
    expect(find.text('Criar sem plano de ensino'), findsOneWidget);
  });

  testWidgets('creates a discipline in the color picked', (tester) async {
    await pumpDisciplines(tester);

    await createManually(tester);
    expect(find.text('Nova disciplina'), findsNWidgets(2));
    await tester.enterText(sheetField(), ' Redes de Computadores ');
    await tapAndSettle(tester, find.bySemanticsLabel('Roxo'));
    await tapAndSettle(tester, find.text('Criar disciplina'));

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Disciplina criada.'), findsOneWidget);
    expect(find.text('Redes de Computadores'), findsOneWidget);
    final created = disciplines.disciplines.last;
    expect(created.name, 'Redes de Computadores');
    expect(created.colorIndex, 3);
  });

  testWidgets('suggests a color no discipline has yet', (tester) async {
    await pumpDisciplines(tester);

    await createManually(tester);

    // Green and blue are taken.
    expect(
      tester.getSemantics(find.bySemanticsLabel('Vermelho')),
      matchesSemantics(
        label: 'Vermelho',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('needs a name that is not taken', (tester) async {
    await pumpDisciplines(tester);
    await createManually(tester);

    await tapAndSettle(tester, find.text('Criar disciplina'));
    expect(find.text('Informe o nome da disciplina.'), findsOneWidget);

    await tester.enterText(sheetField(), 'calculo ii');
    await tester.pump();
    expect(
      find.text('Você já tem uma disciplina com esse nome.'),
      findsOneWidget,
    );
    await tapAndSettle(tester, find.text('Criar disciplina'));

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(disciplines.disciplines, hasLength(2));
  });

  testWidgets('renames a discipline from its menu', (tester) async {
    await pumpDisciplines(tester);

    await openMenu(tester, 'Cálculo II', 'Editar');
    expect(find.text('Editar disciplina'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Cálculo II'), findsOneWidget);

    await tester.enterText(sheetField(), 'Cálculo Diferencial e Integral II');
    await tapAndSettle(tester, find.text('Salvar'));

    expect(find.text('Disciplina salva.'), findsOneWidget);
    expect(find.text('Cálculo Diferencial e Integral II'), findsOneWidget);
    expect(disciplines.disciplines.first.id, _math.id);
    expect(disciplines.disciplines.first.colorIndex, _math.colorIndex);
  });

  testWidgets('edits a discipline from a tap on it', (tester) async {
    await pumpDisciplines(tester);

    await tapAndSettle(tester, find.text('Engenharia de Software I'));

    expect(find.text('Editar disciplina'), findsOneWidget);
  });

  testWidgets('says how many activities go with a deleted discipline', (
    tester,
  ) async {
    await pumpDisciplines(tester);

    await openMenu(tester, 'Cálculo II', 'Excluir');
    expect(find.text('Excluir Cálculo II?'), findsOneWidget);
    expect(
      find.text(
        'A disciplina e as 2 atividades dela vão sair da sua lista. '
        'Não dá para desfazer.',
      ),
      findsOneWidget,
    );

    await tapAndSettle(tester, find.widgetWithText(TextButton, 'Excluir'));

    expect(find.text('Disciplina excluída.'), findsOneWidget);
    expect(find.text('Cálculo II'), findsNothing);
    expect(disciplines.disciplines.map((discipline) => discipline.id), [
      _software.id,
    ]);
  });

  testWidgets('keeps the discipline when the deletion is canceled', (
    tester,
  ) async {
    await pumpDisciplines(tester);

    await openMenu(tester, 'Engenharia de Software I', 'Excluir');
    expect(
      find.text('A disciplina vai sair da sua lista. Não dá para desfazer.'),
      findsOneWidget,
    );
    await tapAndSettle(tester, find.widgetWithText(TextButton, 'Cancelar'));

    expect(disciplines.disciplines, hasLength(2));
    expect(find.text('Engenharia de Software I'), findsOneWidget);
  });

  testWidgets('warns when saving fails', (tester) async {
    await pumpDisciplines(tester);
    disciplines.fails = true;

    await createManually(tester);
    await tester.enterText(sheetField(), 'Redes de Computadores');
    await tapAndSettle(tester, find.text('Criar disciplina'));

    expect(find.text('Algo deu errado. Tente novamente.'), findsOneWidget);
  });

  testWidgets('offers a retry when the list does not load', (tester) async {
    await pumpDisciplines(tester, loadingFails: true);

    expect(find.byType(ErrorView), findsOneWidget);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    useSmallScreenWithLargeText(tester);
    await pumpDisciplines(tester);
    expect(tester.takeException(), isNull);

    await createManually(tester);
    expect(tester.takeException(), isNull);
  });
}
