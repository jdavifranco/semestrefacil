sealed class HomeEffect {}

class HomeErrorEffect extends HomeEffect {
  /// Falls back to a generic localized message when null.
  final String? message;

  HomeErrorEffect({this.message});
}
