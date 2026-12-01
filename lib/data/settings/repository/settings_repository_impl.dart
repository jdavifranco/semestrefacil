import 'package:injectable/injectable.dart';

import '../../../domain/settings/models/theme_preference.dart';
import '../../../domain/settings/repository/settings_repository.dart';
import '../datasource/settings_local_datasource.dart';

@Injectable(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource _localDataSource;

  SettingsRepositoryImpl(this._localDataSource);

  @override
  ThemePreference getThemePreference() {
    final saved = _localDataSource.getThemeMode();
    return ThemePreference.values.firstWhere(
      (preference) => preference.name == saved,
      orElse: () => ThemePreference.system,
    );
  }

  @override
  Future<void> saveThemePreference(ThemePreference preference) {
    return _localDataSource.saveThemeMode(preference.name);
  }
}
