import '../../disciplines/models/discipline.dart';

/// Saved by name, so renaming one needs a migration. Adding one doesn't.
enum ActivityType {
  exam,
  assignment,
  exerciseList,
  seminar,
  presentation,
  other;

  bool get isExam => this == ActivityType.exam;
}

class Activity {
  final String id;
  final Discipline discipline;
  final ActivityType type;
  final String title;
  final DateTime date;

  const Activity({
    required this.id,
    required this.discipline,
    required this.type,
    required this.title,
    required this.date,
  });

  /// Calendar days from [today] to [date]; negative once the date has passed.
  int daysFrom(DateTime today) {
    // UTC days always have 24 hours, so daylight saving can't skew the count.
    final from = DateTime.utc(today.year, today.month, today.day);
    final to = DateTime.utc(date.year, date.month, date.day);
    return to.difference(from).inDays;
  }
}

/// An activity not saved yet.
class NewActivity {
  final Discipline discipline;
  final ActivityType type;
  final String title;
  final DateTime date;

  const NewActivity({
    required this.discipline,
    required this.type,
    required this.title,
    required this.date,
  });
}
