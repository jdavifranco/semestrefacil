sealed class ActivityFormEffect {}

class ActivityFormErrorEffect extends ActivityFormEffect {
  /// Falls back to a generic localized message when null.
  final String? message;

  ActivityFormErrorEffect({this.message});
}

class ActivitySavedEffect extends ActivityFormEffect {}
