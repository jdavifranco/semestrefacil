import 'package:injectable/injectable.dart';

import '../models/photo.dart';
import '../repository/photos_repository.dart';

/// Android may close the app while the camera is open. This brings the student
/// back to where they were, with the photo they took.
@injectable
class RecoverPhotos {
  final PhotosRepository _photosRepository;

  RecoverPhotos(this._photosRepository);

  /// Null when nothing was interrupted.
  String? get disciplineId => _photosRepository.getInterruptedDisciplineId();

  Future<AddedPhotos?> call(String disciplineId) {
    return _photosRepository.recoverPhotos(disciplineId);
  }
}
