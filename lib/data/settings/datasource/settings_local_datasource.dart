import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@injectable
class SettingsLocalDataSource {
  static const _themeModeKey = 'app_theme_mode';

  final SharedPreferences _prefs;

  SettingsLocalDataSource(this._prefs);

  String? getThemeMode() => _prefs.getString(_themeModeKey);

  Future<void> saveThemeMode(String themeMode) async {
    await _prefs.setString(_themeModeKey, themeMode);
  }
}
