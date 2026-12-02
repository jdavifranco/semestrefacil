import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/domain/disciplines/models/discipline.dart';
import 'package:semestrefacil/domain/disciplines/use_cases/add_discipline.dart';
import 'package:semestrefacil/domain/disciplines/use_cases/update_discipline.dart';
import 'package:semestrefacil/presentation/theme/app_colors.dart';

import '../../presentation/fake_disciplines_repository.dart';

const _math = Discipline(id: 'math', name: 'Cálculo II', colorIndex: 0);
const _software = Discipline(
  id: 'es',
  name: 'Engenharia de Software I',
  colorIndex: 1,
);

void main() {
  group('AddDiscipline', () {
    test('saves the name without the spaces around it', () async {
      final repository = FakeDisciplinesRepository(const []);

      final added = await AddDiscipline(repository)(
        name: '  Banco de Dados ',
        colorIndex: 2,
      );

      expect(added.name, 'Banco de Dados');
      expect(added.colorIndex, 2);
      expect(repository.disciplines, hasLength(1));
    });

    test('refuses a name the student already has, however written', () {
      final repository = FakeDisciplinesRepository(const [_math]);

      expect(
        AddDiscipline(repository)(name: 'calculo  ii', colorIndex: 0),
        throwsA(isA<DisciplineNameInUseException>()),
      );
    });
  });

  group('UpdateDiscipline', () {
    test('keeps its own name with another color', () async {
      final repository = FakeDisciplinesRepository(const [_math, _software]);

      await UpdateDiscipline(repository)(_math.copyWith(colorIndex: 4));

      expect(repository.disciplines.first.colorIndex, 4);
    });

    test("refuses another discipline's name", () async {
      final repository = FakeDisciplinesRepository(const [_math, _software]);

      await expectLater(
        UpdateDiscipline(repository)(
          _math.copyWith(name: 'Engenharia de software I'),
        ),
        throwsA(isA<DisciplineNameInUseException>()),
      );
      expect(repository.disciplines.first.name, 'Cálculo II');
    });
  });

  group('nextColorIndex', () {
    Discipline withColor(int colorIndex) =>
        Discipline(id: '$colorIndex', name: '', colorIndex: colorIndex);

    test('picks the first free color', () {
      expect(nextColorIndex(const []), 0);
      expect(nextColorIndex([withColor(0), withColor(2)]), 1);
    });

    test('reuses the least used color once all are taken', () {
      final all = [
        for (var index = 0; index < Discipline.colorCount; index++)
          withColor(index),
      ];

      expect(nextColorIndex(all), 0);
      expect(nextColorIndex([...all, withColor(0), withColor(1)]), 2);
    });

    test('has as many colors as both palettes', () {
      expect(AppColors.disciplineColors, hasLength(Discipline.colorCount));
      expect(AppColors.darkDisciplineColors, hasLength(Discipline.colorCount));
    });
  });
}
