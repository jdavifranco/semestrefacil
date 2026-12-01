import 'package:injectable/injectable.dart';

import '../models/activity.dart';
import '../repository/activities_repository.dart';

@injectable
class WatchActivities {
  final ActivitiesRepository _activitiesRepository;

  WatchActivities(this._activitiesRepository);

  Stream<List<Activity>> call() {
    return _activitiesRepository.watchActivities();
  }
}
