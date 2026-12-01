import 'package:injectable/injectable.dart';

import '../../disciplines/models/discipline.dart';
import '../models/activity.dart';
import '../repository/activities_repository.dart';

@injectable
class AddActivity {
  final ActivitiesRepository _activitiesRepository;

  AddActivity(this._activitiesRepository);

  Future<void> call({
    required Discipline discipline,
    required ActivityType type,
    required String title,
    required DateTime date,
  }) {
    return _activitiesRepository.addActivity(
      discipline: discipline,
      type: type,
      title: title,
      date: date,
    );
  }
}
