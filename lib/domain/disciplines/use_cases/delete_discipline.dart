import 'package:injectable/injectable.dart';

import '../repository/disciplines_repository.dart';

/// Deletes a discipline and all of its activities and photos.
@injectable
class DeleteDiscipline {
  final DisciplinesRepository _disciplinesRepository;

  DeleteDiscipline(this._disciplinesRepository);

  Future<void> call(String id) {
    return _disciplinesRepository.deleteDiscipline(id);
  }
}
