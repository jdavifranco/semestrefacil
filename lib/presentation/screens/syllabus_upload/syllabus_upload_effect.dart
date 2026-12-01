sealed class SyllabusUploadEffect {}

class SyllabusUploadErrorEffect extends SyllabusUploadEffect {
  /// Falls back to a generic localized message when null.
  final String? message;

  SyllabusUploadErrorEffect({this.message});
}
