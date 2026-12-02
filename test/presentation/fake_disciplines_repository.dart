import 'package:rxdart/rxdart.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';
import 'package:semestrefacil/domain/disciplines/repository/disciplines_repository.dart';

class FakeDisciplinesRepository implements DisciplinesRepository {
  final BehaviorSubject<List<Discipline>> _subject;
  var _nextId = 0;

  /// Makes every call fail.
  bool fails;

  FakeDisciplinesRepository(List<Discipline> disciplines, {this.fails = false})
    : _subject = BehaviorSubject.seeded([...disciplines]);

  List<Discipline> get disciplines => _subject.value;

  @override
  Stream<List<Discipline>> watchDisciplines() =>
      fails ? Stream.error(Exception('unavailable')) : _subject.stream;

  @override
  Future<List<Discipline>> getDisciplines() async {
    _failIfNeeded();
    return [...disciplines];
  }

  @override
  Future<Discipline> addDiscipline({
    required String name,
    required int colorIndex,
  }) async {
    _failIfNeeded();
    final discipline = Discipline(
      id: 'new-${_nextId++}',
      name: name,
      colorIndex: colorIndex,
    );
    _subject.add([...disciplines, discipline]);
    return discipline;
  }

  @override
  Future<void> updateDiscipline(Discipline discipline) async {
    _failIfNeeded();
    _subject.add([
      for (final current in disciplines)
        current.id == discipline.id ? discipline : current,
    ]);
  }

  @override
  Future<void> deleteDiscipline(String id) async {
    _failIfNeeded();
    _subject.add([
      for (final discipline in disciplines)
        if (discipline.id != id) discipline,
    ]);
  }

  void _failIfNeeded() {
    if (fails) throw Exception('unavailable');
  }
}
