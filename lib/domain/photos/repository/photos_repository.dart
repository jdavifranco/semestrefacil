import '../models/photo.dart';

abstract class PhotosRepository {
  /// Emits a discipline's photos, the latest day first and in the order they
  /// were added within a day, and again after every change.
  Stream<List<Photo>> watchPhotos(String disciplineId);

  /// Emits how many photos each discipline has, by its id, and again after
  /// every change. Disciplines without photos are left out.
  Stream<Map<String, int>> watchPhotoCounts();

  /// Opens the camera or the gallery and keeps a copy of what the student
  /// chose. Returns null when they leave without a photo.
  Future<AddedPhotos?> addPhotos({
    required String disciplineId,
    required PhotoSource source,
  });

  /// The discipline that was getting photos when Android closed the app, which
  /// it may do to free memory for the camera. Null when there is none.
  String? getInterruptedDisciplineId();

  /// Keeps the photos taken while the app was closed, if [disciplineId] was
  /// getting them. Returns null when there are none.
  Future<AddedPhotos?> recoverPhotos(String disciplineId);

  Future<void> changeDate(Photo photo, DateTime date);

  Future<void> deletePhoto(Photo photo);
}
