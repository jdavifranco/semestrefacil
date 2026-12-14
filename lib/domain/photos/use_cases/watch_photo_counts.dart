import 'package:injectable/injectable.dart';

import '../repository/photos_repository.dart';

/// How many photos each discipline has, by its id.
@injectable
class WatchPhotoCounts {
  final PhotosRepository _photosRepository;

  WatchPhotoCounts(this._photosRepository);

  Stream<Map<String, int>> call() {
    return _photosRepository.watchPhotoCounts();
  }
}
