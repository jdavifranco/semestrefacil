import 'package:injectable/injectable.dart';

import '../models/activity.dart';
import '../repository/activities_repository.dart';

@injectable
class GetActivity {
  final ActivitiesRepository _activitiesRepository;

  GetActivity(this._activitiesRepository);

  Future<Activity?> call(String id) {
    return _activitiesRepository.getActivity(id);
  }
}
