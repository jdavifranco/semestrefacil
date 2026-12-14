import 'package:injectable/injectable.dart';

import '../../database/app_database.dart';

@injectable
class DisciplinesLocalDataSource {
  final AppDatabase _database;

  DisciplinesLocalDataSource(this._database);

  Stream<List<DisciplineRow>> watchDisciplines() {
    return _database.select(_database.disciplines).watch();
  }

  Future<List<DisciplineRow>> getDisciplines() {
    return _database.select(_database.disciplines).get();
  }

  /// Returns the new row.
  Future<DisciplineRow> insertDiscipline(DisciplinesCompanion discipline) {
    return _database.into(_database.disciplines).insertReturning(discipline);
  }

  Future<void> updateDiscipline(int id, DisciplinesCompanion discipline) async {
    final statement = _database.update(_database.disciplines)
      ..where((table) => table.id.equals(id));
    await statement.write(discipline);
  }

  /// Deletes the discipline's activities and photos first, as their foreign
  /// keys require, in one transaction: all go, or none. Returns the names of
  /// the photos' files, which are still to be deleted.
  Future<List<String>> deleteDiscipline(int id) {
    return _database.transaction(() async {
      await (_database.delete(
        _database.activities,
      )..where((table) => table.disciplineId.equals(id))).go();
      final photos = await (_database.delete(
        _database.photos,
      )..where((table) => table.disciplineId.equals(id))).goAndReturn();
      await (_database.delete(
        _database.disciplines,
      )..where((table) => table.id.equals(id))).go();
      return [for (final photo in photos) photo.fileName];
    });
  }
}
