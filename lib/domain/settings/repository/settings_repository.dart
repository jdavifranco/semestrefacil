import '../models/theme_preference.dart';

abstract class SettingsRepository {
  ThemePreference getThemePreference();
  Future<void> saveThemePreference(ThemePreference preference);
}
