import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/syllabus/models/syllabus_draft.dart';
import 'package:semestrefacil/domain/syllabus/models/syllabus_file.dart';
import 'package:semestrefacil/domain/syllabus/models/syllabus_reading.dart';
import 'package:semestrefacil/domain/syllabus/repository/syllabus_repository.dart';
import 'package:semestrefacil/domain/syllabus/use_cases/pick_syllabus_file.dart';
import 'package:semestrefacil/domain/syllabus/use_cases/read_syllabus_file.dart';
import 'package:semestrefacil/presentation/screens/syllabus_review/syllabus_review_entry.dart';
import 'package:semestrefacil/presentation/screens/syllabus_upload/syllabus_upload_bloc.dart';
import 'package:semestrefacil/presentation/screens/syllabus_upload/syllabus_upload_screen.dart';

import '../../pump_screen.dart';

class _FakeSyllabusRepository implements SyllabusRepository {
  SyllabusFile? nextFile;
  bool pickFails = false;
  final readings = <String, StreamController<SyllabusReading>>{};

  @override
  Future<SyllabusFile?> pickFile() async {
    if (pickFails) throw Exception('no permission');
    return nextFile;
  }

  @override
  Stream<SyllabusReading> readFile(SyllabusFile file) {
    final controller = StreamController<SyllabusReading>();
    readings[file.id] = controller;
    return controller.stream;
  }
}

const _calculus = SyllabusFile(
  id: '1',
  name: 'calculo.pdf',
  sizeInBytes: 1250 * 1024,
  path: '/cache/calculo.pdf',
);
const _database = SyllabusFile(
  id: '2',
  name: 'bd.pdf',
  sizeInBytes: 96 * 1024,
  path: '/cache/bd.pdf',
);

SyllabusReadingDone _done(String disciplineName, int dateCount) {
  return SyllabusReadingDone(
    SyllabusDraft(
      disciplineName: disciplineName,
      activities: [
        for (var day = 1; day <= dateCount; day++)
          SuggestedActivity(
            type: ActivityType.exam,
            title: 'Prova $day',
            date: DateTime(2026, 10, day),
          ),
      ],
    ),
  );
}

void main() {
  late _FakeSyllabusRepository repository;

  Future<SyllabusUploadBloc> pumpUpload(WidgetTester tester) async {
    repository = _FakeSyllabusRepository();
    final bloc = SyllabusUploadBloc(
      PickSyllabusFile(repository),
      ReadSyllabusFile(repository),
    );
    addTearDown(bloc.close);
    await pumpScreen(
      tester,
      BlocProvider.value(value: bloc, child: const SyllabusUploadScreen()),
    );
    return bloc;
  }

  Future<void> pick(WidgetTester tester, SyllabusFile file) async {
    repository.nextFile = file;
    final another = find.text('Adicionar outro PDF');
    await tester.tap(
      another.evaluate().isEmpty
          ? find.widgetWithText(ElevatedButton, 'Escolher PDF')
          : another,
    );
    await tester.pumpAndSettle();
  }

  Future<void> read(
    WidgetTester tester,
    SyllabusFile file,
    SyllabusReading reading,
  ) async {
    repository.readings[file.id]!.add(reading);
    await tester.pumpAndSettle();
  }

  ElevatedButton bottomButton(WidgetTester tester) =>
      tester.widget(find.byType(ElevatedButton));

  testWidgets('starts inviting to pick a PDF and says where it is kept', (
    tester,
  ) async {
    await pumpUpload(tester);

    expect(find.text('Adicione os PDFs do semestre'), findsOneWidget);
    expect(find.textContaining('só neste aparelho'), findsOneWidget);
    expect(find.textContaining('o plano oficial'), findsOneWidget);
  });

  testWidgets('shows the reading and waits for it to finish', (tester) async {
    await pumpUpload(tester);

    await pick(tester, _calculus);
    await read(tester, _calculus, const SyllabusReadingInProgress(0.45));

    expect(find.text('calculo.pdf'), findsOneWidget);
    expect(find.text('1,2 MB'), findsOneWidget);
    expect(find.text('Lendo o plano… 45%'), findsOneWidget);
    expect(bottomButton(tester).onPressed, isNull);

    await read(tester, _calculus, _done('Cálculo II', 3));

    expect(find.text('Cálculo II'), findsOneWidget);
    expect(find.text('3 datas encontradas'), findsOneWidget);
    // Nothing is saved before the review.
    expect(find.text('Ver atividades'), findsNothing);
  });

  testWidgets('the bottom button leads to the review, not to another PDF', (
    tester,
  ) async {
    await pumpUpload(tester);
    await pick(tester, _calculus);

    await read(tester, _calculus, _done('Cálculo II', 3));

    expect(
      find.widgetWithText(ElevatedButton, 'Revisar e salvar'),
      findsOneWidget,
    );
    expect(bottomButton(tester).onPressed, isNotNull);
    expect(find.text('3 datas para conferir em Cálculo II'), findsOneWidget);
    expect(find.text('Escolher PDF'), findsNothing);
    // Only there: a second button on the file would do the same.
    expect(find.text('Revisar e salvar'), findsOneWidget);
  });

  testWidgets('with files left to review, each one has its button', (
    tester,
  ) async {
    final bloc = await pumpUpload(tester);
    await pick(tester, _calculus);
    await read(tester, _calculus, _done('Cálculo II', 3));
    await pick(tester, _database);

    // The bottom button waits for the second file, but the first is ready.
    expect(bottomButton(tester).onPressed, isNull);
    expect(
      find.widgetWithText(OutlinedButton, 'Revisar e salvar'),
      findsOneWidget,
    );

    await read(tester, _database, _done('Banco de Dados', 4));
    expect(
      find.widgetWithText(OutlinedButton, 'Revisar e salvar'),
      findsNWidgets(2),
    );
    expect(find.text('4 datas para conferir em Banco de Dados'), findsOneWidget);

    // One saved: the bottom button moves on to the other.
    bloc.markSaved(_database, 4);
    await tester.pumpAndSettle();
    expect(find.text('3 datas para conferir em Cálculo II'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNothing);
    expect(find.text('Ver atividades'), findsNothing);
  });

  testWidgets('suggests adding the dates by hand when none is found', (
    tester,
  ) async {
    await pumpUpload(tester);
    await pick(tester, _database);

    await read(tester, _database, _done('Banco de Dados', 0));

    expect(find.text('Nenhuma data encontrada'), findsOneWidget);
    expect(find.textContaining('cadastre as datas à mão'), findsOneWidget);
    expect(find.text('Revisar e salvar'), findsNothing);
  });

  testWidgets('adds up the activities saved from every file', (tester) async {
    final bloc = await pumpUpload(tester);

    for (final (file, count) in [(_calculus, 3), (_database, 4)]) {
      await pick(tester, file);
      await read(tester, file, _done(file.name, count));
      bloc.markSaved(file, count);
    }
    await tester.pumpAndSettle();

    expect(find.text('3 atividades salvas'), findsOneWidget);
    expect(find.text('Revisar e salvar'), findsNothing);
    expect(find.text('7 atividades salvas'), findsOneWidget);
    expect(find.text('Ver atividades'), findsOneWidget);
  });

  testWidgets('reviews the dates found and keeps what was saved', (
    tester,
  ) async {
    repository = _FakeSyllabusRepository();
    final bloc = SyllabusUploadBloc(
      PickSyllabusFile(repository),
      ReadSyllabusFile(repository),
    );
    addTearDown(bloc.close);
    SyllabusDraft? reviewed;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => BlocProvider.value(
            value: bloc,
            child: const SyllabusUploadScreen(),
          ),
        ),
        GoRoute(
          path: SyllabusReviewEntry.path,
          builder: (context, state) {
            reviewed = state.extra as SyllabusDraft?;
            return Scaffold(
              body: TextButton(
                onPressed: () => context.pop(2),
                child: const Text('save two'),
              ),
            );
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpRouter(tester, router);

    await pick(tester, _calculus);
    await read(tester, _calculus, _done('Cálculo II', 3));
    await tester.tap(find.text('Revisar e salvar'));
    await tester.pumpAndSettle();

    expect(reviewed?.disciplineName, 'Cálculo II');
    expect(reviewed?.activities, hasLength(3));

    await tester.tap(find.text('save two'));
    await tester.pumpAndSettle();

    expect(bloc.state.uploads.single.savedCount, 2);
    expect(find.text('2 atividades salvas'), findsNWidgets(2));
  });

  testWidgets('a failed reading can be retried', (tester) async {
    await pumpUpload(tester);
    await pick(tester, _database);

    await read(tester, _database, const SyllabusReadingFailed());
    expect(find.text('Não foi possível ler este PDF.'), findsOneWidget);
    expect(find.text('Escolher PDF'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(find.text('Lendo o plano… 0%'), findsOneWidget);
  });

  testWidgets('a reading that throws counts as failed', (tester) async {
    await pumpUpload(tester);
    await pick(tester, _database);

    repository.readings[_database.id]!.addError(Exception('corrupted'));
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível ler este PDF.'), findsOneWidget);
  });

  testWidgets('removing a file stops its reading', (tester) async {
    await pumpUpload(tester);
    await pick(tester, _database);

    await tester.tap(find.byTooltip('Remover bd.pdf'));
    await tester.pumpAndSettle();

    expect(find.text('bd.pdf'), findsNothing);
    expect(find.text('Adicione os PDFs do semestre'), findsOneWidget);
    expect(repository.readings[_database.id]!.hasListener, isFalse);
  });

  testWidgets('leaving the picker without a file changes nothing', (
    tester,
  ) async {
    final bloc = await pumpUpload(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Escolher PDF'));
    await tester.pumpAndSettle();

    expect(bloc.state.uploads, isEmpty);
    expect(bottomButton(tester).onPressed, isNotNull);
  });

  testWidgets('warns when the picker fails', (tester) async {
    await pumpUpload(tester);
    repository.pickFails = true;

    await tester.tap(find.widgetWithText(ElevatedButton, 'Escolher PDF'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Algo deu errado. Tente novamente.'), findsOneWidget);
    expect(bottomButton(tester).onPressed, isNotNull);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    useSmallScreenWithLargeText(tester);
    await pumpUpload(tester);
    expect(tester.takeException(), isNull);

    await pick(tester, _calculus);
    await read(tester, _calculus, const SyllabusReadingFailed());
    await pick(tester, _database);
    await read(
      tester,
      _database,
      _done('Fundamentos de Sistemas Distribuídos e Paralelos', 12),
    );

    expect(tester.takeException(), isNull);
  });
}
