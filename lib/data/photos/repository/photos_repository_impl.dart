import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

import '../../../domain/photos/models/photo.dart';
import '../../../domain/photos/repository/photos_repository.dart';
import '../../database/app_database.dart';
import '../datasource/image_picker_datasource.dart';
import '../datasource/interrupted_photos_local_datasource.dart';
import '../datasource/photo_files_datasource.dart';
import '../datasource/photos_local_datasource.dart';

@Injectable(as: PhotosRepository)
class PhotosRepositoryImpl implements PhotosRepository {
  final PhotosLocalDataSource _localDataSource;
  final PhotoFilesDataSource _filesDataSource;
  final ImagePickerDataSource _pickerDataSource;
  final InterruptedPhotosLocalDataSource _interruptedDataSource;
  final DateTime Function() _now;

  PhotosRepositoryImpl(
    this._localDataSource,
    this._filesDataSource,
    this._pickerDataSource,
    this._interruptedDataSource, {
    @ignoreParam this._now = DateTime.now,
  });

  @override
  Stream<List<Photo>> watchPhotos(String disciplineId) async* {
    final folder = await _filesDataSource.getFolder();
    yield* _localDataSource
        .watchPhotos(int.parse(disciplineId))
        .map((rows) => [for (final row in rows) row.toDomain(folder)]);
  }

  @override
  Stream<Map<String, int>> watchPhotoCounts() {
    return _localDataSource.watchCounts().map(
      (counts) => {
        for (final MapEntry(key: id, value: count) in counts.entries)
          '$id': count,
      },
    );
  }

  @override
  Future<AddedPhotos?> addPhotos({
    required String disciplineId,
    required PhotoSource source,
  }) async {
    await _interruptedDataSource.saveDisciplineId(disciplineId);
    final List<String> paths;
    try {
      paths = switch (source) {
        PhotoSource.camera => [?await _pickerDataSource.takePhoto()],
        PhotoSource.gallery => await _pickerDataSource.pickPhotos(),
      };
    } finally {
      await _interruptedDataSource.clear();
    }
    return _save(
      paths,
      disciplineId: disciplineId,
      areNew: source == PhotoSource.camera,
    );
  }

  @override
  String? getInterruptedDisciplineId() =>
      _interruptedDataSource.getDisciplineId();

  @override
  Future<AddedPhotos?> recoverPhotos(String disciplineId) async {
    if (getInterruptedDisciplineId() != disciplineId) return null;
    await _interruptedDataSource.clear();
    return _save(
      await _pickerDataSource.retrieveLostPhotos(),
      disciplineId: disciplineId,
      areNew: false,
    );
  }

  @override
  Future<void> changeDate(Photo photo, DateTime date) {
    return _localDataSource.updateDate(int.parse(photo.id), date);
  }

  @override
  Future<void> deletePhoto(Photo photo) async {
    // The row goes first: a photo without its file would show as broken.
    await _localDataSource.deletePhoto(int.parse(photo.id));
    await _filesDataSource.delete([p.basename(photo.path)]);
  }

  /// Photos that [areNew] were just taken, so they are from today whatever
  /// the camera says.
  Future<AddedPhotos?> _save(
    List<String> paths, {
    required String disciplineId,
    required bool areNew,
  }) async {
    if (paths.isEmpty) return null;
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final rows = <PhotosCompanion>[];
    var undatedCount = 0;
    try {
      for (final (index, path) in paths.indexed) {
        final date = areNew ? today : await _readDate(path, today);
        if (date == null) undatedCount++;
        final fileName =
            '${now.microsecondsSinceEpoch}_$index${p.extension(path)}';
        rows.add(
          PhotosCompanion.insert(
            disciplineId: int.parse(disciplineId),
            fileName: fileName,
            date: date ?? today,
          ),
        );
        await _filesDataSource.save(path, fileName);
      }
      await _localDataSource.insertPhotos(rows);
    } catch (_) {
      // All or nothing, so trying again doesn't repeat some of them.
      await _filesDataSource.delete([
        for (final row in rows) row.fileName.value,
      ]);
      rethrow;
    }
    return AddedPhotos(count: rows.length, undatedCount: undatedCount);
  }

  /// Null when the photo doesn't say its date, or says one that can't be right,
  /// as the ones of a camera whose clock was never set.
  Future<DateTime?> _readDate(String path, DateTime today) async {
    final date = await _filesDataSource.readDate(path);
    if (date == null || date.year < 2000 || date.isAfter(today)) return null;
    return date;
  }
}

extension PhotoRowMapper on PhotoRow {
  Photo toDomain(String folder) => Photo(
    id: '$id',
    disciplineId: '$disciplineId',
    path: p.join(folder, fileName),
    date: date,
  );
}
