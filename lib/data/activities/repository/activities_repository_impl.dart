import 'package:injectable/injectable.dart';

import '../../../domain/activities/models/activity.dart';
import '../../../domain/activities/repository/activities_repository.dart';
import '../../../domain/disciplines/models/discipline.dart';
import '../../database/app_database.dart';
import '../../disciplines/repository/disciplines_repository_impl.dart';
import '../datasource/activities_local_datasource.dart';

@Injectable(as: ActivitiesRepository)
class ActivitiesRepositoryImpl implements ActivitiesRepository {
  final ActivitiesLocalDataSource _localDataSource;

  ActivitiesRepositoryImpl(this._localDataSource);

  @override
  Stream<List<Activity>> watchActivities() {
    return _localDataSource.watchActivities().map(
      (rows) => [for (final row in rows) _toDomain(row)],
    );
  }

  @override
  Future<Activity?> getActivity(String id) async {
    final rowId = int.tryParse(id);
    if (rowId == null) return null;
    final row = await _localDataSource.getActivity(rowId);
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<void> addActivity({
    required Discipline discipline,
    required ActivityType type,
    required String title,
    required DateTime date,
  }) {
    return _localDataSource.insertActivity(
      ActivitiesCompanion.insert(
        disciplineId: int.parse(discipline.id),
        type: type,
        title: title,
        date: date,
      ),
    );
  }

  @override
  Future<void> addActivities(List<NewActivity> activities) {
    return _localDataSource.insertActivities([
      for (final activity in activities)
        ActivitiesCompanion.insert(
          disciplineId: int.parse(activity.discipline.id),
          type: activity.type,
          title: activity.title,
          date: activity.date,
        ),
    ]);
  }

  @override
  Future<void> updateActivity(Activity activity) {
    return _localDataSource.updateActivity(
      int.parse(activity.id),
      ActivitiesCompanion.insert(
        disciplineId: int.parse(activity.discipline.id),
        type: activity.type,
        title: activity.title,
        date: activity.date,
      ),
    );
  }

  @override
  Future<void> deleteActivity(String id) {
    return _localDataSource.deleteActivity(int.parse(id));
  }

  Activity _toDomain(ActivityWithDisciplineRow row) => Activity(
    id: '${row.activity.id}',
    discipline: row.discipline.toDomain(),
    type: row.activity.type,
    title: row.activity.title,
    date: row.activity.date,
  );
}
