import 'package:injectable/injectable.dart';

import '../models/photo.dart';
import '../repository/photos_repository.dart';

@injectable
class DeletePhoto {
  final PhotosRepository _photosRepository;

  DeletePhoto(this._photosRepository);

  Future<void> call(Photo photo) {
    return _photosRepository.deletePhoto(photo);
  }
}
