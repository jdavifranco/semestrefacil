import '../models/syllabus_file.dart';
import '../models/syllabus_reading.dart';

abstract class SyllabusRepository {
  /// Returns null when the student leaves the picker without choosing a file.
  Future<SyllabusFile?> pickFile();

  /// Emits the progress and ends with [SyllabusReadingDone] or
  /// [SyllabusReadingFailed].
  Stream<SyllabusReading> readFile(SyllabusFile file);
}
