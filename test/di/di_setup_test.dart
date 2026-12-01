import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/data/database/app_database.dart';
import 'package:semestrefacil/di/di_setup.dart';
import 'package:semestrefacil/domain/settings/models/theme_preference.dart';
import 'package:semestrefacil/domain/settings/use_cases/get_theme_preference.dart';
import 'package:semestrefacil/domain/settings/use_cases/save_theme_preference.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
  });

  tearDown(() => getIt.reset());

  test('resolves the settings use cases over the same storage', () async {
    await getIt<SaveThemePreference>()(ThemePreference.dark);

    expect(getIt<GetThemePreference>()(), ThemePreference.dark);
  });

  test('shares one database across the app', () {
    expect(getIt<AppDatabase>(), same(getIt<AppDatabase>()));
  });
}
