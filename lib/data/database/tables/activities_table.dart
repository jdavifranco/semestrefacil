import 'package:drift/drift.dart';

import '../../../domain/activities/models/activity.dart';
import 'disciplines_table.dart';

@DataClassName('ActivityRow')
class Activities extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get disciplineId => integer().references(Disciplines, #id)();
  TextColumn get type => textEnum<ActivityType>()();
  TextColumn get title => text()();
  TextColumn get date => text().map(const DayConverter())();
}

/// Keeps only the day, as `yyyy-MM-dd`. A timestamp would move the activity to
/// another day when the phone changes time zone.
class DayConverter extends TypeConverter<DateTime, String> {
  const DayConverter();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse(fromDb);

  @override
  String toSql(DateTime value) {
    final year = '${value.year}'.padLeft(4, '0');
    final month = '${value.month}'.padLeft(2, '0');
    final day = '${value.day}'.padLeft(2, '0');
    return '$year-$month-$day';
  }
}
