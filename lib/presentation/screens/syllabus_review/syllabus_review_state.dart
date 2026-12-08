import '../../../domain/disciplines/models/discipline.dart';
import '../../../domain/syllabus/models/syllabus_draft.dart';

class ReviewItem {
  final SuggestedActivity activity;
  final bool isSelected;

  const ReviewItem({required this.activity, this.isSelected = true});
}

class SyllabusReviewState {
  final String disciplineName;
  final List<ReviewItem> items;

  /// The ones already saved, to tell when the activities join one of them.
  final List<Discipline> disciplines;
  final bool isSaving;

  /// Set by the first attempt to save, so nothing is flagged before that.
  final bool showErrors;

  const SyllabusReviewState({
    required this.disciplineName,
    required this.items,
    this.disciplines = const [],
    this.isSaving = false,
    this.showErrors = false,
  });

  bool get isNameMissing => disciplineName.trim().isEmpty;

  int get selectedCount => items.where((item) => item.isSelected).length;

  Discipline? get existingDiscipline {
    if (isNameMissing) return null;
    return disciplines
        .where((discipline) => discipline.isNamed(disciplineName))
        .firstOrNull;
  }

  SyllabusReviewState copyWith({
    String? disciplineName,
    List<ReviewItem>? items,
    List<Discipline>? disciplines,
    bool? isSaving,
    bool? showErrors,
  }) {
    return SyllabusReviewState(
      disciplineName: disciplineName ?? this.disciplineName,
      items: items ?? this.items,
      disciplines: disciplines ?? this.disciplines,
      isSaving: isSaving ?? this.isSaving,
      showErrors: showErrors ?? this.showErrors,
    );
  }
}
