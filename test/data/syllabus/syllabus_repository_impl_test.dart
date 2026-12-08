import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/data/syllabus/datasource/file_picker_datasource.dart';
import 'package:semestrefacil/data/syllabus/datasource/pdf_text_datasource.dart';
import 'package:semestrefacil/data/syllabus/repository/syllabus_repository_impl.dart';
import 'package:semestrefacil/domain/syllabus/models/syllabus_file.dart';
import 'package:semestrefacil/domain/syllabus/models/syllabus_reading.dart';
import 'package:semestrefacil/domain/syllabus/parsing/syllabus_parser.dart';

class _FakeFilePicker implements FilePickerDataSource {
  PickedFile? next;

  @override
  Future<PickedFile?> pickPdf() async => next;
}

class _FakePdfText implements PdfTextDataSource {
  final List<List<String>> pages;
  final Object? error;

  _FakePdfText(this.pages, {this.error});

  @override
  Stream<PdfPageLines> readPages(String path) async* {
    for (final (index, lines) in pages.indexed) {
      yield (pageNumber: index + 1, pageCount: pages.length, lines: lines);
    }
    if (error case final error?) throw error;
  }
}

const _file = SyllabusFile(
  id: '1',
  name: 'calculo.pdf',
  sizeInBytes: 2048,
  path: '/cache/calculo.pdf',
);

void main() {
  SyllabusRepositoryImpl repositoryOf(
    _FakePdfText pdf, {
    _FakeFilePicker? picker,
  }) {
    return SyllabusRepositoryImpl(
      picker ?? _FakeFilePicker(),
      pdf,
      SyllabusParser(),
      now: () => DateTime(2026, 8, 20),
    );
  }

  test('describes the picked file', () async {
    final picker = _FakeFilePicker()
      ..next = (name: 'bd.pdf', path: '/cache/bd.pdf', sizeInBytes: 96);
    final repository = repositoryOf(_FakePdfText([]), picker: picker);

    final file = await repository.pickFile();

    expect(file?.name, 'bd.pdf');
    expect(file?.path, '/cache/bd.pdf');
    expect(file?.sizeInBytes, 96);
  });

  test('picks nothing when the student leaves the picker', () async {
    expect(await repositoryOf(_FakePdfText([])).pickFile(), isNull);
  });

  test('reports each page, then what the syllabus says', () async {
    final repository = repositoryOf(
      _FakePdfText([
        ['Disciplina: Cálculo II'],
        ['Cronograma:', '1   15/09   Prova 1'],
      ]),
    );

    final readings = await repository.readFile(_file).toList();

    expect(
      readings.whereType<SyllabusReadingInProgress>().map((r) => r.progress),
      [0, 0.5, 1],
    );
    final done = readings.last as SyllabusReadingDone;
    expect(done.disciplineName, 'Cálculo II');
    expect(done.draft.activities.single.title, 'Prova 1');
    expect(done.draft.activities.single.date, DateTime(2026, 9, 15));
  });

  test('fails when the PDF cannot be read', () {
    final repository = repositoryOf(
      _FakePdfText([], error: Exception('password')),
    );

    expect(repository.readFile(_file), emitsThrough(emitsError(isException)));
  });
}
