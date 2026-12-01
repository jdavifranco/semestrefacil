import 'package:injectable/injectable.dart';

import '../../../domain/disciplines/models/discipline.dart';
import '../../../domain/disciplines/repository/disciplines_repository.dart';

@Injectable(as: DisciplinesRepository)
class MockDisciplinesRepository implements DisciplinesRepository {
  static const software = Discipline(
    id: 'software',
    name: 'Engenharia de Software I',
    colorIndex: 0,
  );
  static const calculus = Discipline(
    id: 'calculus',
    name: 'Cálculo Diferencial e Integral II',
    colorIndex: 1,
  );
  static const database = Discipline(
    id: 'database',
    name: 'Banco de Dados',
    colorIndex: 2,
  );
  static const networks = Discipline(
    id: 'networks',
    name: 'Redes de Computadores',
    colorIndex: 3,
  );

  @override
  Future<List<Discipline>> getDisciplines() async {
    return const [database, calculus, software, networks];
  }
}
