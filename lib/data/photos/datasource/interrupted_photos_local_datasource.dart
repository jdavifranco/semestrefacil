import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which discipline is getting photos while the camera or the gallery is open.
/// It is still there on the next start when Android closed the app meanwhile.
@injectable
class InterruptedPhotosLocalDataSource {
  static const _disciplineIdKey = 'photos_interrupted_discipline_id';

  final SharedPreferences _prefs;

  InterruptedPhotosLocalDataSource(this._prefs);

  String? getDisciplineId() => _prefs.getString(_disciplineIdKey);

  Future<void> saveDisciplineId(String disciplineId) =>
      _prefs.setString(_disciplineIdKey, disciplineId);

  Future<void> clear() => _prefs.remove(_disciplineIdKey);
}
