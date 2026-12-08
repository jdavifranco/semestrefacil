import 'package:injectable/injectable.dart';

import '../models/discipline.dart';
import '../repository/disciplines_repository.dart';

@injectable
class WatchDisciplines {
  final DisciplinesRepository _disciplinesRepository;

  WatchDisciplines(this._disciplinesRepository);

  Stream<List<Discipline>> call() {
    return _disciplinesRepository.watchDisciplines();
  }
}
