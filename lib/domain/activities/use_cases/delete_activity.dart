import 'package:injectable/injectable.dart';

import '../repository/activities_repository.dart';

@injectable
class DeleteActivity {
  final ActivitiesRepository _activitiesRepository;

  DeleteActivity(this._activitiesRepository);

  Future<void> call(String id) {
    return _activitiesRepository.deleteActivity(id);
  }
}
