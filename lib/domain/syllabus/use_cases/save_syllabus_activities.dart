import 'package:injectable/injectable.dart';

import '../../activities/models/activity.dart';
import '../../activities/repository/activities_repository.dart';
import '../../disciplines/models/discipline.dart';
import '../../disciplines/repository/disciplines_repository.dart';
import '../models/syllabus_draft.dart';

/// Saves the activities the student confirmed from a syllabus, under the
/// discipline with that name. Creates the discipline when there is none yet,
/// so adding the same syllabus twice doesn't split a discipline in two.
@injectable
class SaveSyllabusActivities {
  final DisciplinesRepository _disciplinesRepository;
  final ActivitiesRepository _activitiesRepository;

  SaveSyllabusActivities(
    this._disciplinesRepository,
    this._activitiesRepository,
  );

  Future<Discipline> call({
    required String disciplineName,
    required List<SuggestedActivity> activities,
  }) async {
    final name = disciplineName.trim();
    final disciplines = await _disciplinesRepository.getDisciplines();
    final discipline =
        disciplines
            .where((discipline) => discipline.isNamed(name))
            .firstOrNull ??
        await _disciplinesRepository.addDiscipline(
          name: name,
          colorIndex: nextColorIndex(disciplines),
        );

    await _activitiesRepository.addActivities([
      for (final activity in activities)
        NewActivity(
          discipline: discipline,
          type: activity.type,
          title: activity.title.trim(),
          date: activity.date,
        ),
    ]);
    return discipline;
  }
}
