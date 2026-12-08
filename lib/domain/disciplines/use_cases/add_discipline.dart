import 'package:injectable/injectable.dart';

import '../models/discipline.dart';
import '../repository/disciplines_repository.dart';

@injectable
class AddDiscipline {
  final DisciplinesRepository _disciplinesRepository;

  AddDiscipline(this._disciplinesRepository);

  /// Throws [DisciplineNameInUseException] when another discipline has this
  /// name.
  Future<Discipline> call({
    required String name,
    required int colorIndex,
  }) async {
    final trimmed = name.trim();
    final disciplines = await _disciplinesRepository.getDisciplines();
    if (disciplines.any((discipline) => discipline.isNamed(trimmed))) {
      throw DisciplineNameInUseException(trimmed);
    }
    return _disciplinesRepository.addDiscipline(
      name: trimmed,
      colorIndex: colorIndex,
    );
  }
}
