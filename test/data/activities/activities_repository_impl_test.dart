import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:semestrefacil/data/activities/datasource/activities_local_datasource.dart';
import 'package:semestrefacil/data/activities/repository/activities_repository_impl.dart';
import 'package:semestrefacil/data/database/app_database.dart';
import 'package:semestrefacil/data/disciplines/datasource/disciplines_local_datasource.dart';
import 'package:semestrefacil/data/disciplines/repository/disciplines_repository_impl.dart';
import 'package:semestrefacil/data/photos/datasource/photo_files_datasource.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';

void main() {
  late File file;

  AppDatabase open() => AppDatabase(NativeDatabase(file));

  ActivitiesRepositoryImpl activitiesOf(AppDatabase database) =>
      ActivitiesRepositoryImpl(ActivitiesLocalDataSource(database));

  DisciplinesRepositoryImpl disciplinesOf(AppDatabase database) =>
      DisciplinesRepositoryImpl(
        DisciplinesLocalDataSource(database),
        PhotoFilesDataSource(),
      );

  /// A discipline with one activity, as the student would leave them.
  Future<Activity> seed(AppDatabase database) async {
    final discipline = await disciplinesOf(
      database,
    ).addDiscipline(name: 'Banco de Dados', colorIndex: 1);
    await activitiesOf(database).addActivity(
      discipline: discipline,
      type: ActivityType.assignment,
      title: 'Lista 1',
      date: DateTime(2026, 9, 14),
    );
    return (await activitiesOf(database).watchActivities().first).single;
  }

  setUp(() {
    final folder = Directory.systemTemp.createTempSync('semestrefacil');
    addTearDown(() => folder.deleteSync(recursive: true));
    file = File(p.join(folder.path, 'test.sqlite'));
  });

  test('starts empty', () async {
    final database = open();
    addTearDown(database.close);

    expect(await disciplinesOf(database).getDisciplines(), isEmpty);
    expect(await activitiesOf(database).watchActivities().first, isEmpty);
  });

  test('keeps the changes after the app closes', () async {
    var database = open();
    final discipline = (await seed(database)).discipline;
    await activitiesOf(database).addActivity(
      discipline: discipline,
      type: ActivityType.exam,
      title: 'Prova final',
      date: DateTime(2026, 12, 9, 23, 30),
    );
    await database.close();

    database = open();
    addTearDown(database.close);
    final activities = await activitiesOf(database).watchActivities().first;
    final saved = activities.singleWhere(
      (activity) => activity.title == 'Prova final',
    );

    expect(activities, hasLength(2));
    expect(saved.discipline.id, discipline.id);
    expect(saved.discipline.colorIndex, discipline.colorIndex);
    expect(saved.type, ActivityType.exam);
    expect(saved.date, DateTime(2026, 12, 9));
  });

  test('emits again after every change', () async {
    final database = open();
    addTearDown(database.close);
    final repository = activitiesOf(database);
    final original = await seed(database);

    await repository.updateActivity(
      Activity(
        id: original.id,
        discipline: original.discipline,
        type: original.type,
        title: 'Novo título',
        date: DateTime(2027, 1, 5),
      ),
    );
    final updated = await repository.getActivity(original.id);
    expect(updated?.title, 'Novo título');
    expect(updated?.date, DateTime(2027, 1, 5));

    final withoutIt = expectLater(
      repository.watchActivities().map(
        (activities) => activities.map((activity) => activity.id),
      ),
      emitsThrough(isNot(contains(original.id))),
    );
    await repository.deleteActivity(original.id);
    await withoutIt;
    expect(await repository.getActivity(original.id), isNull);
  });

  test('has no activity for an unknown id', () async {
    final database = open();
    addTearDown(database.close);

    expect(await activitiesOf(database).getActivity('999'), isNull);
    expect(await activitiesOf(database).getActivity('abc'), isNull);
  });

  test('upgrades a database from the version without tables', () async {
    final old = AppDatabase(NativeDatabase(file));
    await old.customStatement('DROP TABLE activities');
    await old.customStatement('DROP TABLE disciplines');
    await old.customStatement('PRAGMA user_version = 1');
    await old.close();

    final database = open();
    addTearDown(database.close);

    await seed(database);
    expect(await activitiesOf(database).watchActivities().first, hasLength(1));
  });

  test('adds many activities at once', () async {
    final database = open();
    addTearDown(database.close);
    final discipline = await disciplinesOf(
      database,
    ).addDiscipline(name: 'Análise Numérica', colorIndex: 0);

    await activitiesOf(database).addActivities([
      NewActivity(
        discipline: discipline,
        type: ActivityType.exam,
        title: 'Prova 1',
        date: DateTime(2026, 10, 2),
      ),
      NewActivity(
        discipline: discipline,
        type: ActivityType.exerciseList,
        title: 'Atividade prática 1',
        date: DateTime(2026, 9, 30),
      ),
    ]);

    final saved = await activitiesOf(database).watchActivities().first;
    expect(saved.map((activity) => activity.title), [
      'Atividade prática 1',
      'Prova 1',
    ]);
  });
}
