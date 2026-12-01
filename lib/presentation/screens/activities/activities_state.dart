import '../../../domain/activities/models/activity.dart';
import '../../../domain/disciplines/models/discipline.dart';

enum ActivityFilter {
  all,
  exams,
  tasks;

  bool accepts(Activity activity) => switch (this) {
    ActivityFilter.all => true,
    ActivityFilter.exams => activity.type.isExam,
    ActivityFilter.tasks => !activity.type.isExam,
  };
}

/// A discipline's activities, with the nearest date first on both sides.
class DisciplineActivities {
  final Discipline discipline;
  final List<Activity> upcoming;
  final List<Activity> past;

  const DisciplineActivities({
    required this.discipline,
    required this.upcoming,
    required this.past,
  });
}

class ActivitiesState {
  /// How close a date has to be to count as near.
  static const nearDays = 7;

  final bool isLoading;
  final bool hasError;
  final DateTime today;
  final List<Activity> activities;
  final ActivityFilter filter;
  final Set<String> collapsedDisciplineIds;

  const ActivitiesState({
    this.isLoading = true,
    this.hasError = false,
    required this.today,
    this.activities = const [],
    this.filter = ActivityFilter.all,
    this.collapsedDisciplineIds = const {},
  });

  int daysUntil(Activity activity) => activity.daysFrom(today);

  bool isPast(Activity activity) => daysUntil(activity) < 0;

  bool isNear(Activity activity) {
    final days = daysUntil(activity);
    return days >= 0 && days <= nearDays;
  }

  int get nearCount => activities.where(isNear).length;

  /// The closest activity from today on, whatever the filter.
  Activity? get nextUp {
    final upcoming = _upcoming(activities);
    return upcoming.isEmpty ? null : upcoming.first;
  }

  /// Filtered groups, the discipline with the closest date first and the ones
  /// with nothing ahead last.
  List<DisciplineActivities> get groups {
    final byDiscipline = <String, List<Activity>>{};
    for (final activity in activities.where(filter.accepts)) {
      byDiscipline.putIfAbsent(activity.discipline.id, () => []).add(activity);
    }

    final groups = [
      for (final group in byDiscipline.values)
        DisciplineActivities(
          discipline: group.first.discipline,
          upcoming: _upcoming(group),
          past: group.where(isPast).toList()
            ..sort((a, b) => b.date.compareTo(a.date)),
        ),
    ];
    return groups..sort((a, b) {
      if (a.upcoming.isEmpty || b.upcoming.isEmpty) {
        return b.upcoming.length.sign.compareTo(a.upcoming.length.sign);
      }
      return a.upcoming.first.date.compareTo(b.upcoming.first.date);
    });
  }

  List<Activity> _upcoming(List<Activity> activities) {
    return activities.where((activity) => !isPast(activity)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  ActivitiesState copyWith({
    bool? isLoading,
    bool? hasError,
    DateTime? today,
    List<Activity>? activities,
    ActivityFilter? filter,
    Set<String>? collapsedDisciplineIds,
  }) {
    return ActivitiesState(
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      today: today ?? this.today,
      activities: activities ?? this.activities,
      filter: filter ?? this.filter,
      collapsedDisciplineIds:
          collapsedDisciplineIds ?? this.collapsedDisciplineIds,
    );
  }
}
