import '../../../domain/disciplines/models/discipline.dart';

class DisciplinesState {
  final bool isLoading;
  final bool hasError;

  /// By name.
  final List<Discipline> disciplines;

  /// By discipline id. Disciplines without activities are left out.
  final Map<String, int> activityCounts;

  /// By discipline id. Disciplines without photos are left out.
  final Map<String, int> photoCounts;

  const DisciplinesState({
    this.isLoading = true,
    this.hasError = false,
    this.disciplines = const [],
    this.activityCounts = const {},
    this.photoCounts = const {},
  });

  int activityCountOf(Discipline discipline) =>
      activityCounts[discipline.id] ?? 0;

  int photoCountOf(Discipline discipline) => photoCounts[discipline.id] ?? 0;

  DisciplinesState copyWith({
    bool? isLoading,
    bool? hasError,
    List<Discipline>? disciplines,
    Map<String, int>? activityCounts,
    Map<String, int>? photoCounts,
  }) {
    return DisciplinesState(
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      disciplines: disciplines ?? this.disciplines,
      activityCounts: activityCounts ?? this.activityCounts,
      photoCounts: photoCounts ?? this.photoCounts,
    );
  }
}
