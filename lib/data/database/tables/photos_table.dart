import 'package:drift/drift.dart';

import 'activities_table.dart';
import 'disciplines_table.dart';

@DataClassName('PhotoRow')
class Photos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get disciplineId => integer().references(Disciplines, #id)();

  /// Only the name: the folder's full path may change when the app is
  /// restored on another phone.
  TextColumn get fileName => text()();
  TextColumn get date => text().map(const DayConverter())();
}
