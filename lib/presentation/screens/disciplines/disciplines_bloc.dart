import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import '../../../domain/activities/models/activity.dart';
import '../../../domain/activities/use_cases/watch_activities.dart';
import '../../../domain/disciplines/models/discipline.dart';
import '../../../domain/disciplines/use_cases/add_discipline.dart';
import '../../../domain/disciplines/use_cases/delete_discipline.dart';
import '../../../domain/disciplines/use_cases/update_discipline.dart';
import '../../../domain/disciplines/use_cases/watch_disciplines.dart';
import '../../../domain/photos/use_cases/watch_photo_counts.dart';
import 'disciplines_effect.dart';
import 'disciplines_state.dart';

class DisciplinesBloc extends Cubit<DisciplinesState> {
  final WatchDisciplines _watchDisciplines;
  final WatchActivities _watchActivities;
  final WatchPhotoCounts _watchPhotoCounts;
  final AddDiscipline _addDiscipline;
  final UpdateDiscipline _updateDiscipline;
  final DeleteDiscipline _deleteDiscipline;

  StreamSubscription<void>? _subscription;
  final _effectStreamController = BehaviorSubject<DisciplinesEffect>();
  Stream<DisciplinesEffect> get effectStream => _effectStreamController.stream;

  DisciplinesBloc(
    this._watchDisciplines,
    this._watchActivities,
    this._watchPhotoCounts,
    this._addDiscipline,
    this._updateDiscipline,
    this._deleteDiscipline,
  ) : super(const DisciplinesState());

  void init() {
    emit(state.copyWith(isLoading: true, hasError: false));
    _subscription?.cancel();
    _subscription =
        Rx.combineLatest3(
          _watchDisciplines(),
          _watchActivities(),
          _watchPhotoCounts(),
          (disciplines, activities, photoCounts) => state.copyWith(
            isLoading: false,
            disciplines: disciplines,
            activityCounts: _countByDiscipline(activities),
            photoCounts: photoCounts,
          ),
        ).listen(
          emit,
          onError: (_) =>
              emit(state.copyWith(isLoading: false, hasError: true)),
        );
  }

  Future<void> add({required String name, required int colorIndex}) {
    return _run(
      () => _addDiscipline(name: name, colorIndex: colorIndex),
      DisciplineCreatedEffect(),
    );
  }

  Future<void> edit(
    Discipline discipline, {
    required String name,
    required int colorIndex,
  }) {
    return _run(
      () => _updateDiscipline(
        discipline.copyWith(name: name, colorIndex: colorIndex),
      ),
      DisciplineSavedEffect(),
    );
  }

  Future<void> delete(Discipline discipline) {
    return _run(
      () => _deleteDiscipline(discipline.id),
      DisciplineDeletedEffect(),
    );
  }

  /// The lists update by themselves, from the database: only the outcome is
  /// left to tell.
  Future<void> _run(
    Future<void> Function() action,
    DisciplinesEffect done,
  ) async {
    try {
      await action();
      if (isClosed) return;
      _effectStreamController.add(done);
    } on DisciplineNameInUseException {
      if (isClosed) return;
      _effectStreamController.add(DisciplineNameInUseEffect());
    } catch (_) {
      if (isClosed) return;
      _effectStreamController.add(DisciplinesErrorEffect());
    }
  }

  static Map<String, int> _countByDiscipline(List<Activity> activities) {
    final counts = <String, int>{};
    for (final activity in activities) {
      counts.update(
        activity.discipline.id,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    return counts;
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    _effectStreamController.close();
    return super.close();
  }
}
