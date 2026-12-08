import '../../common/plain_text.dart';

class Discipline {
  /// How many colors the palette has. Slots past it repeat the colors.
  static const colorCount = 6;

  final String id;
  final String name;

  /// Slot in the discipline palette, so each discipline keeps its color no
  /// matter the order it is listed in.
  final int colorIndex;

  const Discipline({
    required this.id,
    required this.name,
    required this.colorIndex,
  });

  /// Whether [name] is this discipline's, ignoring case, accents and spacing.
  bool isNamed(String name) => plainText(this.name) == plainText(name);

  Discipline copyWith({String? name, int? colorIndex}) {
    return Discipline(
      id: id,
      name: name ?? this.name,
      colorIndex: colorIndex ?? this.colorIndex,
    );
  }
}

/// The color for a new discipline: the first one no discipline has, or the
/// least used once all are taken.
int nextColorIndex(List<Discipline> disciplines) {
  final uses = List.filled(Discipline.colorCount, 0);
  for (final discipline in disciplines) {
    uses[discipline.colorIndex % Discipline.colorCount]++;
  }
  var least = 0;
  for (var index = 1; index < uses.length; index++) {
    if (uses[index] < uses[least]) least = index;
  }
  return least;
}

/// Thrown when saving a discipline under the name of another one, which
/// would make two disciplines that only differ by their color.
class DisciplineNameInUseException implements Exception {
  final String name;

  const DisciplineNameInUseException(this.name);

  @override
  String toString() => 'DisciplineNameInUseException: $name';
}
