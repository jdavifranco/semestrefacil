import 'package:rxdart/rxdart.dart';
import 'package:semestrefacil/domain/activities/models/activity.dart';
import 'package:semestrefacil/domain/activities/repository/activities_repository.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';

class FakeActivitiesRepository implements ActivitiesRepository {
  final BehaviorSubject<List<Activity>> _subject;

  /// Makes every call fail.
  bool fails;

  FakeActivitiesRepository(List<Activity> activities, {this.fails = false})
    : _subject = BehaviorSubject.seeded(activities);

  List<Activity> get activities => _subject.value;

  @override
  Stream<List<Activity>> watchActivities() =>
      fails ? Stream.error(Exception('unavailable')) : _subject.stream;

  @override
  Future<Activity?> getActivity(String id) async {
    _failIfNeeded();
    return activities.where((activity) => activity.id == id).firstOrNull;
  }

  @override
  Future<void> addActivity({
    required Discipline discipline,
    required ActivityType type,
    required String title,
    required DateTime date,
  }) async {
    _failIfNeeded();
    _subject.add([
      ...activities,
      Activity(
        id: 'new',
        discipline: discipline,
        type: type,
        title: title,
        date: date,
      ),
    ]);
  }

  @override
  Future<void> addActivities(List<NewActivity> activities) async {
    _failIfNeeded();
    _subject.add([
      ...this.activities,
      for (final (index, activity) in activities.indexed)
        Activity(
          id: 'new-$index',
          discipline: activity.discipline,
          type: activity.type,
          title: activity.title,
          date: activity.date,
        ),
    ]);
  }

  @override
  Future<void> updateActivity(Activity activity) async {
    _failIfNeeded();
    _subject.add([
      for (final current in activities)
        current.id == activity.id ? activity : current,
    ]);
  }

  @override
  Future<void> deleteActivity(String id) async {
    _failIfNeeded();
    _subject.add([
      for (final activity in activities)
        if (activity.id != id) activity,
    ]);
  }

  void _failIfNeeded() {
    if (fails) throw Exception('unavailable');
  }
}
