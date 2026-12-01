import '../models/discipline.dart';

abstract class DisciplinesRepository {
  Future<List<Discipline>> getDisciplines();
}
