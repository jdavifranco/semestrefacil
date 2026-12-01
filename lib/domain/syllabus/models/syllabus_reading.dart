sealed class SyllabusReading {
  const SyllabusReading();
}

class SyllabusReadingInProgress extends SyllabusReading {
  /// From 0 to 1.
  final double progress;

  const SyllabusReadingInProgress(this.progress);
}

class SyllabusReadingDone extends SyllabusReading {
  final String disciplineName;
  final int dateCount;

  const SyllabusReadingDone({
    required this.disciplineName,
    required this.dateCount,
  });
}

class SyllabusReadingFailed extends SyllabusReading {
  const SyllabusReadingFailed();
}
