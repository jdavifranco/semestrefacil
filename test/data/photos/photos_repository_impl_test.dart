import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:semestrefacil/data/database/app_database.dart';
import 'package:semestrefacil/data/disciplines/datasource/disciplines_local_datasource.dart';
import 'package:semestrefacil/data/disciplines/repository/disciplines_repository_impl.dart';
import 'package:semestrefacil/data/photos/datasource/image_picker_datasource.dart';
import 'package:semestrefacil/data/photos/datasource/interrupted_photos_local_datasource.dart';
import 'package:semestrefacil/data/photos/datasource/photo_files_datasource.dart';
import 'package:semestrefacil/data/photos/datasource/photos_local_datasource.dart';
import 'package:semestrefacil/data/photos/repository/photos_repository_impl.dart';
import 'package:semestrefacil/domain/photos/models/photo.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeImagePicker implements ImagePickerDataSource {
  List<String> picked = [];
  List<String> lost = [];

  /// Thrown while the camera or the gallery is open, as if the app died there.
  Object? failure;

  @override
  Future<String?> takePhoto() async => (await pickPhotos()).firstOrNull;

  @override
  Future<List<String>> pickPhotos() async {
    if (failure case final failure?) throw failure;
    return picked;
  }

  @override
  Future<List<String>> retrieveLostPhotos() async => lost;
}

void main() {
  late Directory documents;
  late Directory cache;
  late InterruptedPhotosLocalDataSource interrupted;
  late DisciplinesRepositoryImpl disciplines;
  late PhotosRepositoryImpl photos;
  late _FakeImagePicker picker;
  late String mathId;
  late String softwareId;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    documents = Directory.systemTemp.createTempSync('documents');
    cache = Directory.systemTemp.createTempSync('cache');
    addTearDown(() {
      documents.deleteSync(recursive: true);
      cache.deleteSync(recursive: true);
    });
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final files = PhotoFilesDataSource(documents: () async => documents);
    interrupted = InterruptedPhotosLocalDataSource(
      await SharedPreferences.getInstance(),
    );
    disciplines = DisciplinesRepositoryImpl(
      DisciplinesLocalDataSource(database),
      files,
    );
    photos = PhotosRepositoryImpl(
      PhotosLocalDataSource(database),
      files,
      picker = _FakeImagePicker(),
      interrupted,
      now: () => DateTime(2026, 12, 14, 10, 30),
    );
    final math = await disciplines.addDiscipline(
      name: 'Cálculo II',
      colorIndex: 0,
    );
    final software = await disciplines.addDiscipline(
      name: 'Engenharia de Software I',
      colorIndex: 1,
    );
    mathId = math.id;
    softwareId = software.id;
  });

  /// A temporary copy of one of the images beside this test, as the picker
  /// leaves them.
  String temporary(String fixture, [String? name]) {
    final image = File(p.join('test', 'data', 'photos', fixture));
    return image.copySync(p.join(cache.path, name ?? fixture)).path;
  }

  List<FileSystemEntity> savedFiles() {
    final folder = Directory(p.join(documents.path, 'photos'));
    return folder.existsSync() ? folder.listSync() : [];
  }

  test('keeps a copy of a photo just taken, under today', () async {
    // Its own date is four days old: a camera's clock may be wrong.
    final path = temporary('dated.jpg');
    picker.picked = [path];

    final added = await photos.addPhotos(
      disciplineId: mathId,
      source: PhotoSource.camera,
    );

    expect(added!.count, 1);
    expect(added.undatedCount, 0);
    final photo = (await photos.watchPhotos(mathId).first).single;
    expect(photo.date, DateTime(2026, 12, 14));
    expect(File(photo.path).existsSync(), isTrue);
    expect(File(path).existsSync(), isFalse);
    expect(await photos.watchPhotos(softwareId).first, isEmpty);
  });

  test('files gallery photos under the day they were taken', () async {
    picker.picked = [temporary('undated.jpg'), temporary('dated.jpg')];

    final added = await photos.addPhotos(
      disciplineId: mathId,
      source: PhotoSource.gallery,
    );

    expect(added!.count, 2);
    expect(added.undatedCount, 1);
    // The latest day first.
    expect(
      [for (final photo in await photos.watchPhotos(mathId).first) photo.date],
      [DateTime(2026, 12, 14), DateTime(2026, 12, 10)],
    );
  });

  test('adds nothing when the student leaves without a photo', () async {
    final added = await photos.addPhotos(
      disciplineId: mathId,
      source: PhotoSource.camera,
    );

    expect(added, isNull);
    expect(photos.getInterruptedDisciplineId(), isNull);
  });

  test('keeps none of the photos when one fails', () async {
    picker.picked = [temporary('dated.jpg'), p.join(cache.path, 'missing.jpg')];

    await expectLater(
      photos.addPhotos(disciplineId: mathId, source: PhotoSource.gallery),
      throwsA(isA<FileSystemException>()),
    );

    expect(await photos.watchPhotos(mathId).first, isEmpty);
    expect(savedFiles(), isEmpty);
  });

  test('a camera that fails leaves nothing to recover', () async {
    picker.failure = Exception('no camera');

    await expectLater(
      photos.addPhotos(disciplineId: mathId, source: PhotoSource.camera),
      throwsException,
    );

    expect(photos.getInterruptedDisciplineId(), isNull);
  });

  test('recovers a photo taken while the app was closed', () async {
    // What is left when the app dies with the camera open.
    await interrupted.saveDisciplineId(mathId);
    picker.lost = [temporary('dated.jpg')];
    expect(photos.getInterruptedDisciplineId(), mathId);

    expect(await photos.recoverPhotos(softwareId), isNull);
    final added = await photos.recoverPhotos(mathId);

    expect(added!.count, 1);
    expect(await photos.watchPhotos(mathId).first, hasLength(1));
    expect(await photos.recoverPhotos(mathId), isNull);
  });

  test('changes the date and deletes the file with the photo', () async {
    picker.picked = [temporary('dated.jpg')];
    await photos.addPhotos(disciplineId: mathId, source: PhotoSource.gallery);
    final photo = (await photos.watchPhotos(mathId).first).single;

    await photos.changeDate(photo, DateTime(2026, 12, 8));
    final moved = (await photos.watchPhotos(mathId).first).single;
    expect(moved.date, DateTime(2026, 12, 8));

    await photos.deletePhoto(moved);
    expect(await photos.watchPhotos(mathId).first, isEmpty);
    expect(savedFiles(), isEmpty);
  });

  test('a deleted discipline takes only its own photos along', () async {
    picker.picked = [temporary('dated.jpg', '1.jpg'), temporary('dated.jpg')];
    await photos.addPhotos(disciplineId: mathId, source: PhotoSource.gallery);
    picker.picked = [temporary('undated.jpg', '1.png')];
    await photos.addPhotos(
      disciplineId: softwareId,
      source: PhotoSource.gallery,
    );
    expect(await photos.watchPhotoCounts().first, {mathId: 2, softwareId: 1});

    await disciplines.deleteDiscipline(mathId);

    expect(await photos.watchPhotoCounts().first, {softwareId: 1});
    expect(savedFiles(), hasLength(1));
  });
}
