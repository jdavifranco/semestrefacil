sealed class DisciplinesEffect {}

class DisciplinesErrorEffect extends DisciplinesEffect {
  /// Falls back to a generic localized message when null.
  final String? message;

  DisciplinesErrorEffect({this.message});
}

/// Another discipline already has the name.
class DisciplineNameInUseEffect extends DisciplinesEffect {}

class DisciplineCreatedEffect extends DisciplinesEffect {}

class DisciplineSavedEffect extends DisciplinesEffect {}

class DisciplineDeletedEffect extends DisciplinesEffect {}
