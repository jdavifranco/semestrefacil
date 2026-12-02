import 'package:drift/drift.dart';

@DataClassName('DisciplineRow')
class Disciplines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get colorIndex => integer()();
}
