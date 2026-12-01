import 'package:injectable/injectable.dart';

import '../../../domain/syllabus/models/syllabus_file.dart';
import '../../../domain/syllabus/models/syllabus_reading.dart';
import '../../../domain/syllabus/repository/syllabus_repository.dart';

/// Stands in for the file picker and the PDF reader, neither of which exists
/// yet. Each pick returns the next sample, and the samples cover every outcome:
/// dates found, a file that only reads on the second try, and no dates at all.
@LazySingleton(as: SyllabusRepository)
class MockSyllabusRepository implements SyllabusRepository {
  static const _samples = [
    _Sample(
      name: 'plano-engenharia-de-software-1.pdf',
      sizeInBytes: 318 * 1024,
      disciplineName: 'Engenharia de Software I',
      dateCount: 4,
    ),
    _Sample(
      name: 'Plano de Ensino - Calculo II - 2026-2.pdf',
      sizeInBytes: 1250 * 1024,
      disciplineName: 'Cálculo Diferencial e Integral II',
      dateCount: 3,
    ),
    _Sample(
      name: 'redes_plano_digitalizado.pdf',
      sizeInBytes: 4780 * 1024,
      disciplineName: 'Redes de Computadores',
      dateCount: 3,
      failsOnFirstTry: true,
    ),
    _Sample(
      name: 'banco-de-dados.pdf',
      sizeInBytes: 96 * 1024,
      disciplineName: 'Banco de Dados',
      dateCount: 0,
    ),
  ];

  int _pickCount = 0;
  final _failedOnce = <String>{};

  @override
  Future<SyllabusFile?> pickFile() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final index = _pickCount++;
    final sample = _samples[index % _samples.length];
    return SyllabusFile(
      id: '$index',
      name: sample.name,
      sizeInBytes: sample.sizeInBytes,
    );
  }

  @override
  Stream<SyllabusReading> readFile(SyllabusFile file) async* {
    final sample = _samples.firstWhere((sample) => sample.name == file.name);
    final fails = sample.failsOnFirstTry && _failedOnce.add(file.id);

    const steps = 20;
    for (var step = 0; step <= steps; step++) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      yield SyllabusReadingInProgress(step / steps);
      if (fails && step == steps ~/ 2) {
        yield const SyllabusReadingFailed();
        return;
      }
    }
    yield SyllabusReadingDone(
      disciplineName: sample.disciplineName,
      dateCount: sample.dateCount,
    );
  }
}

// ---------------------------------------------------------------------------

class _Sample {
  final String name;
  final int sizeInBytes;
  final String disciplineName;
  final int dateCount;
  final bool failsOnFirstTry;

  const _Sample({
    required this.name,
    required this.sizeInBytes,
    required this.disciplineName,
    required this.dateCount,
    this.failsOnFirstTry = false,
  });
}
