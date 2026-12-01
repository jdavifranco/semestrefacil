import '../../../domain/activities/models/activity.dart';
import '../../../domain/disciplines/models/discipline.dart';

class ActivityFormState {
  final bool isLoading;
  final bool hasError;
  final bool isSaving;

  /// Set by the first attempt to save, so nothing is flagged before that.
  final bool showErrors;
  final List<Discipline> disciplines;
  final ActivityType type;
  final String title;
  final Discipline? discipline;
  final DateTime? date;

  const ActivityFormState({
    this.isLoading = true,
    this.hasError = false,
    this.isSaving = false,
    this.showErrors = false,
    this.disciplines = const [],
    this.type = ActivityType.assignment,
    this.title = '',
    this.discipline,
    this.date,
  });

  bool get isTitleMissing => title.trim().isEmpty;

  ActivityFormState copyWith({
    bool? isLoading,
    bool? hasError,
    bool? isSaving,
    bool? showErrors,
    List<Discipline>? disciplines,
    ActivityType? type,
    String? title,
    Discipline? discipline,
    DateTime? date,
  }) {
    return ActivityFormState(
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      isSaving: isSaving ?? this.isSaving,
      showErrors: showErrors ?? this.showErrors,
      disciplines: disciplines ?? this.disciplines,
      type: type ?? this.type,
      title: title ?? this.title,
      discipline: discipline ?? this.discipline,
      date: date ?? this.date,
    );
  }
}
