import '../models/discipline.dart';

abstract class DisciplinesRepository {
  /// Emits the disciplines by name, and again after every change.
  Stream<List<Discipline>> watchDisciplines();

  /// By name.
  Future<List<Discipline>> getDisciplines();

  Future<Discipline> addDiscipline({
    required String name,
    required int colorIndex,
  });

  Future<void> updateDiscipline(Discipline discipline);

  /// Deletes the discipline's activities with it.
  Future<void> deleteDiscipline(String id);
}
