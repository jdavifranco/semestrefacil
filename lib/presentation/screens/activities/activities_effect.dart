sealed class ActivitiesEffect {}

class ActivitiesErrorEffect extends ActivitiesEffect {
  /// Falls back to a generic localized message when null.
  final String? message;

  ActivitiesErrorEffect({this.message});
}

class ActivityDeletedEffect extends ActivitiesEffect {}
