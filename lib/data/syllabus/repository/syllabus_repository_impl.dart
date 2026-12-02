import 'package:injectable/injectable.dart';

import '../../../domain/syllabus/models/syllabus_file.dart';
import '../../../domain/syllabus/models/syllabus_reading.dart';
import '../../../domain/syllabus/parsing/syllabus_parser.dart';
import '../../../domain/syllabus/repository/syllabus_repository.dart';
import '../datasource/file_picker_datasource.dart';
import '../datasource/pdf_text_datasource.dart';

@Injectable(as: SyllabusRepository)
class SyllabusRepositoryImpl implements SyllabusRepository {
  final FilePickerDataSource _filePickerDataSource;
  final PdfTextDataSource _pdfTextDataSource;
  final SyllabusParser _parser;
  final DateTime Function() _now;

  SyllabusRepositoryImpl(
    this._filePickerDataSource,
    this._pdfTextDataSource,
    this._parser, {
    @ignoreParam this._now = DateTime.now,
  });

  @override
  Future<SyllabusFile?> pickFile() async {
    final file = await _filePickerDataSource.pickPdf();
    if (file == null) return null;
    return SyllabusFile(
      // Unique even when the same PDF is picked twice.
      id: '${_now().microsecondsSinceEpoch}',
      name: file.name,
      sizeInBytes: file.sizeInBytes,
      path: file.path,
    );
  }

  @override
  Stream<SyllabusReading> readFile(SyllabusFile file) async* {
    yield const SyllabusReadingInProgress(0);
    final lines = <String>[];
    await for (final page in _pdfTextDataSource.readPages(file.path)) {
      lines.addAll(page.lines);
      yield SyllabusReadingInProgress(page.pageNumber / page.pageCount);
    }
    final draft = _parser.parse(
      lines: lines,
      fileName: file.name,
      today: _now(),
    );
    yield SyllabusReadingDone(draft);
  }
}
