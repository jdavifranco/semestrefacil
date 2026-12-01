import 'package:injectable/injectable.dart';

import '../models/theme_preference.dart';
import '../repository/settings_repository.dart';

@injectable
class GetThemePreference {
  final SettingsRepository _settingsRepository;

  GetThemePreference(this._settingsRepository);

  ThemePreference call() {
    return _settingsRepository.getThemePreference();
  }
}
