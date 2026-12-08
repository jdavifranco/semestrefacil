import 'syllabus_draft.dart';

sealed class SyllabusReading {
  const SyllabusReading();
}

class SyllabusReadingInProgress extends SyllabusReading {
  /// From 0 to 1.
  final double progress;

  const SyllabusReadingInProgress(this.progress);
}

class SyllabusReadingDone extends SyllabusReading {
  final SyllabusDraft draft;

  const SyllabusReadingDone(this.draft);

  String get disciplineName => draft.disciplineName;

  int get dateCount => draft.activities.length;
}

class SyllabusReadingFailed extends SyllabusReading {
  const SyllabusReadingFailed();
}
