import 'package:injectable/injectable.dart';

import '../models/theme_preference.dart';
import '../repository/settings_repository.dart';

@injectable
class SaveThemePreference {
  final SettingsRepository _settingsRepository;

  SaveThemePreference(this._settingsRepository);

  Future<void> call(ThemePreference preference) {
    return _settingsRepository.saveThemePreference(preference);
  }
}
