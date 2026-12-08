import '../../disciplines/models/discipline.dart';
import '../models/activity.dart';

abstract class ActivitiesRepository {
  /// Emits the current activities and again after every change.
  Stream<List<Activity>> watchActivities();

  /// Returns null when there is no activity with this [id].
  Future<Activity?> getActivity(String id);

  Future<void> addActivity({
    required Discipline discipline,
    required ActivityType type,
    required String title,
    required DateTime date,
  });

  /// Saves all of [activities] or, when something fails, none of them.
  Future<void> addActivities(List<NewActivity> activities);

  Future<void> updateActivity(Activity activity);

  Future<void> deleteActivity(String id);
}
