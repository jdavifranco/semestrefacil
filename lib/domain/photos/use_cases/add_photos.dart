import 'package:injectable/injectable.dart';

import '../models/photo.dart';
import '../repository/photos_repository.dart';

@injectable
class AddPhotos {
  final PhotosRepository _photosRepository;

  AddPhotos(this._photosRepository);

  /// Returns null when the student leaves without a photo.
  Future<AddedPhotos?> call({
    required String disciplineId,
    required PhotoSource source,
  }) {
    return _photosRepository.addPhotos(
      disciplineId: disciplineId,
      source: source,
    );
  }
}
