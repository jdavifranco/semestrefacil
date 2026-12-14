import 'package:drift/drift.dart' show Value;
import 'package:injectable/injectable.dart';

import '../../../domain/common/plain_text.dart';
import '../../../domain/disciplines/models/discipline.dart';
import '../../../domain/disciplines/repository/disciplines_repository.dart';
import '../../database/app_database.dart';
import '../../photos/datasource/photo_files_datasource.dart';
import '../datasource/disciplines_local_datasource.dart';

@Injectable(as: DisciplinesRepository)
class DisciplinesRepositoryImpl implements DisciplinesRepository {
  final DisciplinesLocalDataSource _localDataSource;
  final PhotoFilesDataSource _photoFilesDataSource;

  DisciplinesRepositoryImpl(this._localDataSource, this._photoFilesDataSource);

  @override
  Stream<List<Discipline>> watchDisciplines() {
    return _localDataSource.watchDisciplines().map(_byName);
  }

  @override
  Future<List<Discipline>> getDisciplines() async {
    return _byName(await _localDataSource.getDisciplines());
  }

  @override
  Future<Discipline> addDiscipline({
    required String name,
    required int colorIndex,
  }) async {
    final row = await _localDataSource.insertDiscipline(
      DisciplinesCompanion.insert(name: name, colorIndex: colorIndex),
    );
    return row.toDomain();
  }

  @override
  Future<void> updateDiscipline(Discipline discipline) {
    return _localDataSource.updateDiscipline(
      int.parse(discipline.id),
      DisciplinesCompanion(
        name: Value(discipline.name),
        colorIndex: Value(discipline.colorIndex),
      ),
    );
  }

  @override
  Future<void> deleteDiscipline(String id) async {
    final fileNames = await _localDataSource.deleteDiscipline(int.parse(id));
    await _photoFilesDataSource.delete(fileNames);
  }

  /// SQLite would put "Álgebra" after "Zoologia", so the sorting happens here.
  List<Discipline> _byName(List<DisciplineRow> rows) {
    return [for (final row in rows) row.toDomain()]
      ..sort((a, b) => plainText(a.name).compareTo(plainText(b.name)));
  }
}

extension DisciplineRowMapper on DisciplineRow {
  Discipline toDomain() =>
      Discipline(id: '$id', name: name, colorIndex: colorIndex);
}
