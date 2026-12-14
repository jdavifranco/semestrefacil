import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../database/app_database.dart';

@injectable
class PhotosLocalDataSource {
  final AppDatabase _database;

  PhotosLocalDataSource(this._database);

  Stream<List<PhotoRow>> watchPhotos(int disciplineId) {
    final query = _database.select(_database.photos)
      ..where((table) => table.disciplineId.equals(disciplineId))
      ..orderBy([
        (table) => OrderingTerm.desc(table.date),
        (table) => OrderingTerm.asc(table.id),
      ]);
    return query.watch();
  }

  Stream<Map<int, int>> watchCounts() {
    final disciplineId = _database.photos.disciplineId;
    final count = _database.photos.id.count();
    final query = _database.selectOnly(_database.photos)
      ..addColumns([disciplineId, count])
      ..groupBy([disciplineId]);
    return query.watch().map(
      (rows) => {
        for (final row in rows) row.read(disciplineId)!: row.read(count)!,
      },
    );
  }

  /// All of them, or none.
  Future<void> insertPhotos(List<PhotosCompanion> photos) {
    return _database.batch(
      (batch) => batch.insertAll(_database.photos, photos),
    );
  }

  Future<void> updateDate(int id, DateTime date) async {
    final statement = _database.update(_database.photos)
      ..where((table) => table.id.equals(id));
    await statement.write(PhotosCompanion(date: Value(date)));
  }

  Future<void> deletePhoto(int id) async {
    await (_database.delete(
      _database.photos,
    )..where((table) => table.id.equals(id))).go();
  }
}
