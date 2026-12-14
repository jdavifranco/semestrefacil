import 'package:injectable/injectable.dart';

import '../models/photo.dart';
import '../repository/photos_repository.dart';

@injectable
class ChangePhotoDate {
  final PhotosRepository _photosRepository;

  ChangePhotoDate(this._photosRepository);

  Future<void> call(Photo photo, DateTime date) {
    return _photosRepository.changeDate(photo, date);
  }
}
