sealed class SyllabusReviewEffect {}

class SyllabusReviewSavedEffect extends SyllabusReviewEffect {
  final int count;
  final String disciplineName;

  SyllabusReviewSavedEffect({
    required this.count,
    required this.disciplineName,
  });
}

class SyllabusReviewErrorEffect extends SyllabusReviewEffect {
  /// Falls back to a generic localized message when null.
  final String? message;

  SyllabusReviewErrorEffect({this.message});
}
