import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import '../../../domain/disciplines/use_cases/get_disciplines.dart';
import '../../../domain/syllabus/models/syllabus_draft.dart';
import '../../../domain/syllabus/use_cases/save_syllabus_activities.dart';
import 'syllabus_review_effect.dart';
import 'syllabus_review_state.dart';

class SyllabusReviewBloc extends Cubit<SyllabusReviewState> {
  final GetDisciplines _getDisciplines;
  final SaveSyllabusActivities _saveSyllabusActivities;

  final _effectStreamController = BehaviorSubject<SyllabusReviewEffect>();
  Stream<SyllabusReviewEffect> get effectStream =>
      _effectStreamController.stream;

  SyllabusReviewBloc(
    this._getDisciplines,
    this._saveSyllabusActivities, {
    required SyllabusDraft draft,
  }) : super(
         SyllabusReviewState(
           disciplineName: draft.disciplineName,
           items: [
             for (final activity in draft.activities)
               ReviewItem(activity: activity),
           ],
         ),
       );

  Future<void> init() async {
    try {
      final disciplines = await _getDisciplines();
      if (isClosed) return;
      emit(state.copyWith(disciplines: disciplines));
    } catch (_) {
      // Only used for a hint: the review works without it.
    }
  }

  void changeDisciplineName(String name) =>
      emit(state.copyWith(disciplineName: name));

  void toggle(int index) {
    emit(
      state.copyWith(
        items: [
          for (final (current, item) in state.items.indexed)
            current == index
                ? ReviewItem(
                    activity: item.activity,
                    isSelected: !item.isSelected,
                  )
                : item,
        ],
      ),
    );
  }

  /// A corrected activity is one the student wants, so it gets selected.
  void edit(int index, SuggestedActivity activity) {
    emit(
      state.copyWith(
        items: [
          for (final (current, item) in state.items.indexed)
            current == index ? ReviewItem(activity: activity) : item,
        ],
      ),
    );
  }

  Future<void> save() async {
    if (state.isSaving || state.selectedCount == 0) return;
    if (state.isNameMissing) {
      emit(state.copyWith(showErrors: true));
      return;
    }

    emit(state.copyWith(isSaving: true));
    try {
      final activities = [
        for (final item in state.items)
          if (item.isSelected) item.activity,
      ];
      final discipline = await _saveSyllabusActivities(
        disciplineName: state.disciplineName,
        activities: activities,
      );
      if (isClosed) return;
      _effectStreamController.add(
        SyllabusReviewSavedEffect(
          count: activities.length,
          disciplineName: discipline.name,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(isSaving: false));
      _effectStreamController.add(SyllabusReviewErrorEffect());
    }
  }

  @override
  Future<void> close() {
    _effectStreamController.close();
    return super.close();
  }
}
