import 'package:injectable/injectable.dart';

import '../models/photo.dart';
import '../repository/photos_repository.dart';

@injectable
class WatchPhotos {
  final PhotosRepository _photosRepository;

  WatchPhotos(this._photosRepository);

  Stream<List<Photo>> call(String disciplineId) {
    return _photosRepository.watchPhotos(disciplineId);
  }
}
