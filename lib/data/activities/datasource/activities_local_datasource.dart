import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../database/app_database.dart';

typedef ActivityWithDisciplineRow = ({
  ActivityRow activity,
  DisciplineRow discipline,
});

@injectable
class ActivitiesLocalDataSource {
  final AppDatabase _database;

  ActivitiesLocalDataSource(this._database);

  Stream<List<ActivityWithDisciplineRow>> watchActivities() {
    final query = _joined()
      ..orderBy([
        OrderingTerm.asc(_database.activities.date),
        OrderingTerm.asc(_database.activities.id),
      ]);
    return query.map(_toRow).watch();
  }

  Future<ActivityWithDisciplineRow?> getActivity(int id) {
    final query = _joined()..where(_database.activities.id.equals(id));
    return query.map(_toRow).getSingleOrNull();
  }

  Future<void> insertActivity(ActivitiesCompanion activity) async {
    await _database.into(_database.activities).insert(activity);
  }

  /// In one transaction: all of them are saved, or none.
  Future<void> insertActivities(List<ActivitiesCompanion> activities) {
    return _database.batch(
      (batch) => batch.insertAll(_database.activities, activities),
    );
  }

  Future<void> updateActivity(int id, ActivitiesCompanion activity) async {
    final statement = _database.update(_database.activities)
      ..where((table) => table.id.equals(id));
    await statement.write(activity);
  }

  Future<void> deleteActivity(int id) async {
    final statement = _database.delete(_database.activities)
      ..where((table) => table.id.equals(id));
    await statement.go();
  }

  JoinedSelectStatement<HasResultSet, dynamic> _joined() {
    return _database.select(_database.activities).join([
      innerJoin(
        _database.disciplines,
        _database.disciplines.id.equalsExp(_database.activities.disciplineId),
      ),
    ]);
  }

  ActivityWithDisciplineRow _toRow(TypedResult result) => (
    activity: result.readTable(_database.activities),
    discipline: result.readTable(_database.disciplines),
  );
}
