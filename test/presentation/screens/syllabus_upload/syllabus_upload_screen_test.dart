import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/domain/syllabus/models/syllabus_file.dart';
import 'package:semestrefacil/domain/syllabus/models/syllabus_reading.dart';
import 'package:semestrefacil/domain/syllabus/repository/syllabus_repository.dart';
import 'package:semestrefacil/domain/syllabus/use_cases/pick_syllabus_file.dart';
import 'package:semestrefacil/domain/syllabus/use_cases/read_syllabus_file.dart';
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
);
const _database = SyllabusFile(id: '2', name: 'bd.pdf', sizeInBytes: 96 * 1024);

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

    await read(
      tester,
      _calculus,
      const SyllabusReadingDone(disciplineName: 'Cálculo II', dateCount: 3),
    );

    expect(find.text('Cálculo II'), findsOneWidget);
    expect(find.text('Ver atividades'), findsOneWidget);
    expect(bottomButton(tester).onPressed, isNotNull);
  });

  testWidgets('adds up the dates of every file', (tester) async {
    await pumpUpload(tester);

    for (final (file, count) in [(_calculus, 3), (_database, 4)]) {
      await pick(tester, file);
      await read(
        tester,
        file,
        SyllabusReadingDone(disciplineName: file.id, dateCount: count),
      );
    }

    expect(find.text('7 datas encontradas'), findsOneWidget);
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
      const SyllabusReadingDone(
        disciplineName: 'Fundamentos de Sistemas Distribuídos e Paralelos',
        dateCount: 12,
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
