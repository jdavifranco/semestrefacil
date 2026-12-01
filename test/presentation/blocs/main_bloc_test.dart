import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semestrefacil/data/settings/datasource/settings_local_datasource.dart';
import 'package:semestrefacil/data/settings/repository/settings_repository_impl.dart';
import 'package:semestrefacil/domain/settings/models/theme_preference.dart';
import 'package:semestrefacil/domain/settings/use_cases/get_theme_preference.dart';
import 'package:semestrefacil/domain/settings/use_cases/save_theme_preference.dart';
import 'package:semestrefacil/presentation/blocs/main_bloc/main_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<MainBloc> createBloc() async {
    final repository = SettingsRepositoryImpl(
      SettingsLocalDataSource(await SharedPreferences.getInstance()),
    );
    final bloc = MainBloc(
      GetThemePreference(repository),
      SaveThemePreference(repository),
    );
    addTearDown(bloc.close);
    return bloc;
  }

  test('follows the system theme on a fresh install', () async {
    SharedPreferences.setMockInitialValues({});

    final bloc = await createBloc();

    expect(bloc.state.themeMode, ThemeMode.system);
  });

  test('follows the system theme when the saved value is unknown', () async {
    SharedPreferences.setMockInitialValues({'app_theme_mode': 'sepia'});

    final bloc = await createBloc();

    expect(bloc.state.themeMode, ThemeMode.system);
  });

  test('a theme change is emitted and survives a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final bloc = await createBloc();

    bloc.add(ChangeThemePreference(ThemePreference.dark));
    final state = await bloc.stream.first;

    expect(state.themeMode, ThemeMode.dark);
    final restarted = await createBloc();
    expect(restarted.state.themeMode, ThemeMode.dark);
  });
}
