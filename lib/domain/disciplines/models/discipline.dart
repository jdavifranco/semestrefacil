class Discipline {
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
}
