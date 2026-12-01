import 'package:injectable/injectable.dart';

import '../models/syllabus_file.dart';
import '../models/syllabus_reading.dart';
import '../repository/syllabus_repository.dart';

@injectable
class ReadSyllabusFile {
  final SyllabusRepository _syllabusRepository;

  ReadSyllabusFile(this._syllabusRepository);

  Stream<SyllabusReading> call(SyllabusFile file) {
    return _syllabusRepository.readFile(file);
  }
}
