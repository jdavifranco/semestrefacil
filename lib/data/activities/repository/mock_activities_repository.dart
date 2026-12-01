import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

import '../../../domain/activities/models/activity.dart';
import '../../../domain/activities/repository/activities_repository.dart';
import '../../../domain/disciplines/models/discipline.dart';
import '../../disciplines/repository/mock_disciplines_repository.dart';

/// Sample data for the UI, kept in memory: changes last until the app closes.
/// Dates are relative to today so the list always shows past, near and distant
/// activities.
@LazySingleton(as: ActivitiesRepository)
class MockActivitiesRepository implements ActivitiesRepository {
  static const _software = MockDisciplinesRepository.software;
  static const _calculus = MockDisciplinesRepository.calculus;
  static const _database = MockDisciplinesRepository.database;
  static const _networks = MockDisciplinesRepository.networks;

  static const _samples = [
    (_software, ActivityType.assignment, 'Plano do projeto', -15),
    (_software, ActivityType.assignment, 'Documento de requisitos', 6),
    (_software, ActivityType.exam, 'Prova 1: processos e requisitos', 17),
    (_software, ActivityType.assignment, 'Documento de modelagem', 48),
    (_calculus, ActivityType.exam, 'Prova 1: técnicas de integração', -9),
    (_calculus, ActivityType.exerciseList, 'Lista 3: integrais impróprias', 1),
    (_calculus, ActivityType.exam, 'Prova 2: sequências e séries', 12),
    (_database, ActivityType.exerciseList, 'Lista 2: álgebra relacional', -2),
    (_database, ActivityType.exam, 'Prova 1: modelo relacional e SQL', 0),
    (_database, ActivityType.assignment, 'Modelagem de um sistema real', 23),
    (_networks, ActivityType.exam, 'Prova 1: camada de aplicação', 9),
    (_networks, ActivityType.exerciseList, 'Lista 1: transporte', 19),
    (_networks, ActivityType.exam, 'Prova 2: camada de rede', 54),
  ];

  final _activities = BehaviorSubject.seeded(_createSamples());
  int _nextId = _samples.length;

  @override
  Stream<List<Activity>> watchActivities() async* {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    yield* _activities.stream;
  }

  @override
  Future<Activity?> getActivity(String id) async {
    return _activities.value.where((activity) => activity.id == id).firstOrNull;
  }

  @override
  Future<void> addActivity({
    required Discipline discipline,
    required ActivityType type,
    required String title,
    required DateTime date,
  }) async {
    final activity = Activity(
      id: '${_nextId++}',
      discipline: discipline,
      type: type,
      title: title,
      date: date,
    );
    _activities.add([..._activities.value, activity]);
  }

  @override
  Future<void> updateActivity(Activity activity) async {
    _activities.add([
      for (final current in _activities.value)
        current.id == activity.id ? activity : current,
    ]);
  }

  @override
  Future<void> deleteActivity(String id) async {
    _activities.add([
      for (final activity in _activities.value)
        if (activity.id != id) activity,
    ]);
  }

  static List<Activity> _createSamples() {
    final today = DateTime.now();
    return [
      for (final (index, (discipline, type, title, days)) in _samples.indexed)
        Activity(
          id: '$index',
          discipline: discipline,
          type: type,
          title: title,
          date: DateTime(today.year, today.month, today.day + days),
        ),
    ];
  }
}
