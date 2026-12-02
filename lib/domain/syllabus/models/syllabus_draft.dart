import '../../activities/models/activity.dart';

/// What a syllabus says, as suggestions: the student confirms or corrects them
/// before anything is saved, since the official syllabus and the professor
/// always have the last word.
class SyllabusDraft {
  final String disciplineName;

  /// By date.
  final List<SuggestedActivity> activities;

  const SyllabusDraft({required this.disciplineName, required this.activities});
}

class SuggestedActivity {
  final ActivityType type;
  final String title;
  final DateTime date;

  /// Other dates the syllabus gives for the same activity, when it contradicts
  /// itself. Empty most of the time.
  final List<DateTime> otherDates;

  const SuggestedActivity({
    required this.type,
    required this.title,
    required this.date,
    this.otherDates = const [],
  });

  SuggestedActivity copyWith({
    ActivityType? type,
    String? title,
    DateTime? date,
    List<DateTime>? otherDates,
  }) {
    return SuggestedActivity(
      type: type ?? this.type,
      title: title ?? this.title,
      date: date ?? this.date,
      otherDates: otherDates ?? this.otherDates,
    );
  }
}
