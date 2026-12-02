import 'package:injectable/injectable.dart';

import '../models/discipline.dart';
import '../repository/disciplines_repository.dart';

@injectable
class UpdateDiscipline {
  final DisciplinesRepository _disciplinesRepository;

  UpdateDiscipline(this._disciplinesRepository);

  /// Throws [DisciplineNameInUseException] when another discipline has the
  /// new name.
  Future<Discipline> call(Discipline discipline) async {
    final updated = discipline.copyWith(name: discipline.name.trim());
    final disciplines = await _disciplinesRepository.getDisciplines();
    final isInUse = disciplines.any(
      (other) => other.id != updated.id && other.isNamed(updated.name),
    );
    if (isInUse) throw DisciplineNameInUseException(updated.name);
    await _disciplinesRepository.updateDiscipline(updated);
    return updated;
  }
}
