import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import '../../../domain/activities/models/activity.dart';
import '../../../domain/activities/use_cases/add_activity.dart';
import '../../../domain/activities/use_cases/get_activity.dart';
import '../../../domain/activities/use_cases/update_activity.dart';
import '../../../domain/disciplines/models/discipline.dart';
import '../../../domain/disciplines/use_cases/add_discipline.dart';
import '../../../domain/disciplines/use_cases/get_disciplines.dart';
import 'activity_form_effect.dart';
import 'activity_form_state.dart';

class ActivityFormBloc extends Cubit<ActivityFormState> {
  final GetDisciplines _getDisciplines;
  final GetActivity _getActivity;
  final AddActivity _addActivity;
  final UpdateActivity _updateActivity;
  final AddDiscipline _addDiscipline;

  /// Null when adding a new activity.
  final String? activityId;

  final _effectStreamController = BehaviorSubject<ActivityFormEffect>();
  Stream<ActivityFormEffect> get effectStream => _effectStreamController.stream;

  ActivityFormBloc(
    this._getDisciplines,
    this._getActivity,
    this._addActivity,
    this._updateActivity,
    this._addDiscipline, {
    this.activityId,
  }) : super(const ActivityFormState());

  bool get isEditing => activityId != null;

  Future<void> init() async {
    emit(state.copyWith(isLoading: true, hasError: false));
    try {
      final id = activityId;
      final disciplines = await _getDisciplines();
      final activity = id == null ? null : await _getActivity(id);
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          hasError: isEditing && activity == null,
          disciplines: disciplines,
          type: activity?.type,
          title: activity?.title,
          discipline: activity?.discipline,
          date: activity?.date,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, hasError: true));
    }
  }

  void changeType(ActivityType type) => emit(state.copyWith(type: type));

  void changeTitle(String title) => emit(state.copyWith(title: title));

  void changeDiscipline(Discipline? discipline) =>
      emit(state.copyWith(discipline: discipline));

  void changeDate(DateTime? date) => emit(state.copyWith(date: date));

  /// Creates a discipline and picks it for the activity.
  Future<void> addDiscipline({
    required String name,
    required int colorIndex,
  }) async {
    try {
      final discipline = await _addDiscipline(
        name: name,
        colorIndex: colorIndex,
      );
      final disciplines = await _getDisciplines();
      if (isClosed) return;
      emit(state.copyWith(disciplines: disciplines, discipline: discipline));
    } catch (_) {
      if (isClosed) return;
      _effectStreamController.add(ActivityFormErrorEffect());
    }
  }

  Future<void> save() async {
    if (state.isSaving) return;

    final id = activityId;
    final discipline = state.discipline;
    final date = state.date;
    if (state.isTitleMissing || discipline == null || date == null) {
      emit(state.copyWith(showErrors: true));
      return;
    }

    emit(state.copyWith(isSaving: true));
    try {
      final title = state.title.trim();
      if (id == null) {
        await _addActivity(
          discipline: discipline,
          type: state.type,
          title: title,
          date: date,
        );
      } else {
        await _updateActivity(
          Activity(
            id: id,
            discipline: discipline,
            type: state.type,
            title: title,
            date: date,
          ),
        );
      }
      if (isClosed) return;
      _effectStreamController.add(ActivitySavedEffect());
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(isSaving: false));
      _effectStreamController.add(ActivityFormErrorEffect());
    }
  }

  @override
  Future<void> close() {
    _effectStreamController.close();
    return super.close();
  }
}
