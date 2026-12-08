import '../../../domain/activities/models/activity.dart';

class CalendarState {
  final bool isLoading;
  final bool hasError;
  final DateTime today;

  /// First day of the month on screen.
  final DateTime month;

  /// Null when the whole month is listed.
  final DateTime? selectedDay;

  final List<Activity> activities;

  const CalendarState({
    this.isLoading = true,
    this.hasError = false,
    required this.today,
    required this.month,
    this.selectedDay,
    this.activities = const [],
  });

  bool get isCurrentMonth =>
      month.year == today.year && month.month == today.month;

  int get daysInMonth => DateTime(month.year, month.month + 1, 0).day;

  bool isToday(DateTime day) => _isSameDay(day, today);

  bool isSelected(DateTime day) {
    final selected = selectedDay;
    return selected != null && _isSameDay(day, selected);
  }

  List<Activity> activitiesOn(DateTime day) =>
      activities.where((activity) => _isSameDay(activity.date, day)).toList();

  /// Activities of the selected day, or of the whole month, by date.
  List<Activity> get listed {
    final selected = selectedDay;
    if (selected != null) return activitiesOn(selected);
    return activities.where((activity) {
      return activity.date.year == month.year &&
          activity.date.month == month.month;
    }).toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  CalendarState copyWith({
    bool? isLoading,
    bool? hasError,
    DateTime? today,
    DateTime? month,
    DateTime? selectedDay,
    bool clearSelectedDay = false,
    List<Activity>? activities,
  }) {
    return CalendarState(
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      today: today ?? this.today,
      month: month ?? this.month,
      selectedDay: clearSelectedDay ? null : (selectedDay ?? this.selectedDay),
      activities: activities ?? this.activities,
    );
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
