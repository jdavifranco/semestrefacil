// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:semestrefacil/data/activities/repository/mock_activities_repository.dart'
    as _i363;
import 'package:semestrefacil/data/database/app_database.dart' as _i69;
import 'package:semestrefacil/data/disciplines/repository/mock_disciplines_repository.dart'
    as _i793;
import 'package:semestrefacil/data/settings/datasource/settings_local_datasource.dart'
    as _i320;
import 'package:semestrefacil/data/settings/repository/settings_repository_impl.dart'
    as _i832;
import 'package:semestrefacil/data/syllabus/repository/mock_syllabus_repository.dart'
    as _i591;
import 'package:semestrefacil/di/drift_module.dart' as _i248;
import 'package:semestrefacil/di/preferences_module.dart' as _i774;
import 'package:semestrefacil/domain/activities/repository/activities_repository.dart'
    as _i212;
import 'package:semestrefacil/domain/activities/use_cases/add_activity.dart'
    as _i356;
import 'package:semestrefacil/domain/activities/use_cases/delete_activity.dart'
    as _i488;
import 'package:semestrefacil/domain/activities/use_cases/get_activity.dart'
    as _i863;
import 'package:semestrefacil/domain/activities/use_cases/update_activity.dart'
    as _i789;
import 'package:semestrefacil/domain/activities/use_cases/watch_activities.dart'
    as _i99;
import 'package:semestrefacil/domain/disciplines/repository/disciplines_repository.dart'
    as _i26;
import 'package:semestrefacil/domain/disciplines/use_cases/get_disciplines.dart'
    as _i679;
import 'package:semestrefacil/domain/settings/repository/settings_repository.dart'
    as _i910;
import 'package:semestrefacil/domain/settings/use_cases/get_theme_preference.dart'
    as _i382;
import 'package:semestrefacil/domain/settings/use_cases/save_theme_preference.dart'
    as _i193;
import 'package:semestrefacil/domain/syllabus/repository/syllabus_repository.dart'
    as _i564;
import 'package:semestrefacil/domain/syllabus/use_cases/pick_syllabus_file.dart'
    as _i124;
import 'package:semestrefacil/domain/syllabus/use_cases/read_syllabus_file.dart'
    as _i381;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

// initializes the registration of main-scope dependencies inside of GetIt
Future<_i174.GetIt> $initGetIt(
  _i174.GetIt getIt, {
  String? environment,
  _i526.EnvironmentFilter? environmentFilter,
}) async {
  final gh = _i526.GetItHelper(getIt, environment, environmentFilter);
  final preferencesModule = _$PreferencesModule();
  final driftModule = _$DriftModule();
  await gh.singletonAsync<_i460.SharedPreferences>(
    () => preferencesModule.preferences,
    preResolve: true,
  );
  gh.lazySingleton<_i69.AppDatabase>(
    () => driftModule.database,
    dispose: _i248.closeDatabase,
  );
  gh.lazySingleton<_i212.ActivitiesRepository>(
    () => _i363.MockActivitiesRepository(),
  );
  gh.lazySingleton<_i564.SyllabusRepository>(
    () => _i591.MockSyllabusRepository(),
  );
  gh.factory<_i26.DisciplinesRepository>(
    () => _i793.MockDisciplinesRepository(),
  );
  gh.factory<_i356.AddActivity>(
    () => _i356.AddActivity(gh<_i212.ActivitiesRepository>()),
  );
  gh.factory<_i488.DeleteActivity>(
    () => _i488.DeleteActivity(gh<_i212.ActivitiesRepository>()),
  );
  gh.factory<_i863.GetActivity>(
    () => _i863.GetActivity(gh<_i212.ActivitiesRepository>()),
  );
  gh.factory<_i789.UpdateActivity>(
    () => _i789.UpdateActivity(gh<_i212.ActivitiesRepository>()),
  );
  gh.factory<_i99.WatchActivities>(
    () => _i99.WatchActivities(gh<_i212.ActivitiesRepository>()),
  );
  gh.factory<_i679.GetDisciplines>(
    () => _i679.GetDisciplines(gh<_i26.DisciplinesRepository>()),
  );
  gh.factory<_i124.PickSyllabusFile>(
    () => _i124.PickSyllabusFile(gh<_i564.SyllabusRepository>()),
  );
  gh.factory<_i381.ReadSyllabusFile>(
    () => _i381.ReadSyllabusFile(gh<_i564.SyllabusRepository>()),
  );
  gh.factory<_i320.SettingsLocalDataSource>(
    () => _i320.SettingsLocalDataSource(gh<_i460.SharedPreferences>()),
  );
  gh.factory<_i910.SettingsRepository>(
    () => _i832.SettingsRepositoryImpl(gh<_i320.SettingsLocalDataSource>()),
  );
  gh.factory<_i382.GetThemePreference>(
    () => _i382.GetThemePreference(gh<_i910.SettingsRepository>()),
  );
  gh.factory<_i193.SaveThemePreference>(
    () => _i193.SaveThemePreference(gh<_i910.SettingsRepository>()),
  );
  return getIt;
}

class _$PreferencesModule extends _i774.PreferencesModule {}

class _$DriftModule extends _i248.DriftModule {}
