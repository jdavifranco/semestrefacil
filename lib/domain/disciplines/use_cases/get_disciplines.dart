import 'package:injectable/injectable.dart';

import '../models/discipline.dart';
import '../repository/disciplines_repository.dart';

@injectable
class GetDisciplines {
  final DisciplinesRepository _disciplinesRepository;

  GetDisciplines(this._disciplinesRepository);

  Future<List<Discipline>> call() {
    return _disciplinesRepository.getDisciplines();
  }
}
