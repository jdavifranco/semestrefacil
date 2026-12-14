import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/data/activities/datasource/activities_local_datasource.dart';
import 'package:semestrefacil/data/activities/repository/activities_repository_impl.dart';
import 'package:semestrefacil/data/database/app_database.dart';
import 'package:semestrefacil/data/disciplines/datasource/disciplines_local_datasource.dart';
import 'package:semestrefacil/data/disciplines/repository/disciplines_repository_impl.dart';
import 'package:semestrefacil/data/photos/datasource/photo_files_datasource.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';

void main() {
  late DisciplinesRepositoryImpl disciplines;
  late ActivitiesRepositoryImpl activities;

  setUp(() {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    disciplines = DisciplinesRepositoryImpl(
      DisciplinesLocalDataSource(database),
      PhotoFilesDataSource(documents: () async => Directory.systemTemp),
    );
    activities = ActivitiesRepositoryImpl(ActivitiesLocalDataSource(database));
  });

  List<String> names(List<Discipline> list) => [
    for (final discipline in list) discipline.name,
  ];

  test('lists by name, accents included', () async {
    for (final name in ['Cálculo II', 'Banco de Dados', 'Álgebra Linear']) {
      await disciplines.addDiscipline(name: name, colorIndex: 0);
    }

    expect(names(await disciplines.getDisciplines()), [
      'Álgebra Linear',
      'Banco de Dados',
      'Cálculo II',
    ]);
  });

  test('saves a new name and color, and tells whoever watches', () async {
    final added = await disciplines.addDiscipline(
      name: 'Calculo 2',
      colorIndex: 0,
    );
    final renamed = expectLater(
      disciplines.watchDisciplines().map(names),
      emitsThrough(['Cálculo II']),
    );

    await disciplines.updateDiscipline(
      added.copyWith(name: 'Cálculo II', colorIndex: 3),
    );

    await renamed;
    final saved = (await disciplines.getDisciplines()).single;
    expect(saved.id, added.id);
    expect(saved.colorIndex, 3);
  });

  test('deletes a discipline with its activities only', () async {
    final math = await disciplines.addDiscipline(
      name: 'Cálculo II',
      colorIndex: 0,
    );
    final software = await disciplines.addDiscipline(
      name: 'Engenharia de Software I',
      colorIndex: 1,
    );
    await activities.addActivities([
      for (final (discipline, title) in [
        (math, 'Prova 1'),
        (math, 'Lista 1'),
        (software, 'Seminário 1'),
      ])
        NewActivity(
          discipline: discipline,
          type: ActivityType.exam,
          title: title,
          date: DateTime(2026, 10, 2),
        ),
    ]);

    await disciplines.deleteDiscipline(math.id);

    expect(names(await disciplines.getDisciplines()), [
      'Engenharia de Software I',
    ]);
    expect(
      [
        for (final activity in await activities.watchActivities().first)
          activity.title,
      ],
      ['Seminário 1'],
    );
  });
}
