import 'package:injectable/injectable.dart';

import '../models/syllabus_file.dart';
import '../repository/syllabus_repository.dart';

@injectable
class PickSyllabusFile {
  final SyllabusRepository _syllabusRepository;

  PickSyllabusFile(this._syllabusRepository);

  Future<SyllabusFile?> call() {
    return _syllabusRepository.pickFile();
  }
}
