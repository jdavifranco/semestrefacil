import 'package:injectable/injectable.dart';

import '../models/activity.dart';
import '../repository/activities_repository.dart';

@injectable
class UpdateActivity {
  final ActivitiesRepository _activitiesRepository;

  UpdateActivity(this._activitiesRepository);

  Future<void> call(Activity activity) {
    return _activitiesRepository.updateActivity(activity);
  }
}
