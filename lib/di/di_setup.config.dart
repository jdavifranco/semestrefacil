// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as _i163;
import 'package:get_it/get_it.dart' as _i174;
import 'package:image_picker/image_picker.dart' as _i183;
import 'package:injectable/injectable.dart' as _i526;
import 'package:semestrefacil/data/activities/datasource/activities_local_datasource.dart'
    as _i760;
import 'package:semestrefacil/data/activities/repository/activities_repository_impl.dart'
    as _i639;
import 'package:semestrefacil/data/database/app_database.dart' as _i69;
import 'package:semestrefacil/data/disciplines/datasource/disciplines_local_datasource.dart'
    as _i507;
import 'package:semestrefacil/data/disciplines/repository/disciplines_repository_impl.dart'
    as _i517;
import 'package:semestrefacil/data/photos/datasource/image_picker_datasource.dart'
    as _i544;
import 'package:semestrefacil/data/photos/datasource/interrupted_photos_local_datasource.dart'
    as _i770;
import 'package:semestrefacil/data/photos/datasource/photo_files_datasource.dart'
    as _i294;
import 'package:semestrefacil/data/photos/datasource/photos_local_datasource.dart'
    as _i593;
import 'package:semestrefacil/data/photos/repository/photos_repository_impl.dart'
    as _i1059;
import 'package:semestrefacil/data/reminders/datasource/notifications_datasource.dart'
    as _i993;
import 'package:semestrefacil/data/reminders/datasource/reminder_settings_local_datasource.dart'
    as _i371;
import 'package:semestrefacil/data/reminders/repository/reminders_repository_impl.dart'
    as _i960;
import 'package:semestrefacil/data/settings/datasource/settings_local_datasource.dart'
    as _i320;
import 'package:semestrefacil/data/settings/repository/settings_repository_impl.dart'
    as _i832;
import 'package:semestrefacil/data/syllabus/datasource/file_picker_datasource.dart'
    as _i486;
import 'package:semestrefacil/data/syllabus/datasource/pdf_text_datasource.dart'
    as _i822;
import 'package:semestrefacil/data/syllabus/repository/syllabus_repository_impl.dart'
    as _i270;
import 'package:semestrefacil/di/drift_module.dart' as _i248;
import 'package:semestrefacil/di/image_picker_module.dart' as _i587;
import 'package:semestrefacil/di/notifications_module.dart' as _i1014;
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
import 'package:semestrefacil/domain/disciplines/use_cases/add_discipline.dart'
    as _i572;
import 'package:semestrefacil/domain/disciplines/use_cases/delete_discipline.dart'
    as _i258;
import 'package:semestrefacil/domain/disciplines/use_cases/get_disciplines.dart'
    as _i679;
import 'package:semestrefacil/domain/disciplines/use_cases/update_discipline.dart'
    as _i667;
import 'package:semestrefacil/domain/disciplines/use_cases/watch_disciplines.dart'
    as _i755;
import 'package:semestrefacil/domain/photos/repository/photos_repository.dart'
    as _i680;
import 'package:semestrefacil/domain/photos/use_cases/add_photos.dart' as _i787;
import 'package:semestrefacil/domain/photos/use_cases/change_photo_date.dart'
    as _i705;
import 'package:semestrefacil/domain/photos/use_cases/delete_photo.dart'
    as _i945;
import 'package:semestrefacil/domain/photos/use_cases/recover_photos.dart'
    as _i1032;
import 'package:semestrefacil/domain/photos/use_cases/watch_photo_counts.dart'
    as _i466;
import 'package:semestrefacil/domain/photos/use_cases/watch_photos.dart'
    as _i971;
import 'package:semestrefacil/domain/reminders/repository/reminders_repository.dart'
    as _i974;
import 'package:semestrefacil/domain/reminders/use_cases/get_reminder_settings.dart'
    as _i944;
import 'package:semestrefacil/domain/reminders/use_cases/reminder_permission.dart'
    as _i694;
import 'package:semestrefacil/domain/reminders/use_cases/save_reminder_settings.dart'
    as _i550;
import 'package:semestrefacil/domain/reminders/use_cases/schedule_reminders.dart'
    as _i52;
import 'package:semestrefacil/domain/settings/repository/settings_repository.dart'
    as _i910;
import 'package:semestrefacil/domain/settings/use_cases/get_theme_preference.dart'
    as _i382;
import 'package:semestrefacil/domain/settings/use_cases/save_theme_preference.dart'
    as _i193;
import 'package:semestrefacil/domain/syllabus/parsing/syllabus_parser.dart'
    as _i617;
import 'package:semestrefacil/domain/syllabus/repository/syllabus_repository.dart'
    as _i564;
import 'package:semestrefacil/domain/syllabus/use_cases/pick_syllabus_file.dart'
    as _i124;
import 'package:semestrefacil/domain/syllabus/use_cases/read_syllabus_file.dart'
    as _i381;
import 'package:semestrefacil/domain/syllabus/use_cases/save_syllabus_activities.dart'
    as _i347;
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
  final imagePickerModule = _$ImagePickerModule();
  final notificationsModule = _$NotificationsModule();
  gh.factory<_i294.PhotoFilesDataSource>(() => _i294.PhotoFilesDataSource());
  gh.factory<_i486.FilePickerDataSource>(() => _i486.FilePickerDataSource());
  gh.factory<_i822.PdfTextDataSource>(() => _i822.PdfTextDataSource());
  gh.factory<_i617.SyllabusParser>(() => _i617.SyllabusParser());
  await gh.singletonAsync<_i460.SharedPreferences>(
    () => preferencesModule.preferences,
    preResolve: true,
  );
  gh.lazySingleton<_i69.AppDatabase>(
    () => driftModule.database,
    dispose: _i248.closeDatabase,
  );
  gh.lazySingleton<_i183.ImagePicker>(() => imagePickerModule.imagePicker);
  gh.lazySingleton<_i163.FlutterLocalNotificationsPlugin>(
    () => notificationsModule.notifications,
  );
  gh.factory<_i564.SyllabusRepository>(
    () => _i270.SyllabusRepositoryImpl(
      gh<_i486.FilePickerDataSource>(),
      gh<_i822.PdfTextDataSource>(),
      gh<_i617.SyllabusParser>(),
    ),
  );
  gh.factory<_i124.PickSyllabusFile>(
    () => _i124.PickSyllabusFile(gh<_i564.SyllabusRepository>()),
  );
  gh.factory<_i381.ReadSyllabusFile>(
    () => _i381.ReadSyllabusFile(gh<_i564.SyllabusRepository>()),
  );
  gh.factory<_i770.InterruptedPhotosLocalDataSource>(
    () => _i770.InterruptedPhotosLocalDataSource(gh<_i460.SharedPreferences>()),
  );
  gh.factory<_i371.ReminderSettingsLocalDataSource>(
    () => _i371.ReminderSettingsLocalDataSource(gh<_i460.SharedPreferences>()),
  );
  gh.factory<_i320.SettingsLocalDataSource>(
    () => _i320.SettingsLocalDataSource(gh<_i460.SharedPreferences>()),
  );
  gh.factory<_i760.ActivitiesLocalDataSource>(
    () => _i760.ActivitiesLocalDataSource(gh<_i69.AppDatabase>()),
  );
  gh.factory<_i507.DisciplinesLocalDataSource>(
    () => _i507.DisciplinesLocalDataSource(gh<_i69.AppDatabase>()),
  );
  gh.factory<_i593.PhotosLocalDataSource>(
    () => _i593.PhotosLocalDataSource(gh<_i69.AppDatabase>()),
  );
  gh.lazySingleton<_i993.NotificationsDataSource>(
    () => _i993.NotificationsDataSource(
      gh<_i163.FlutterLocalNotificationsPlugin>(),
    ),
  );
  gh.factory<_i910.SettingsRepository>(
    () => _i832.SettingsRepositoryImpl(gh<_i320.SettingsLocalDataSource>()),
  );
  gh.factory<_i974.RemindersRepository>(
    () => _i960.RemindersRepositoryImpl(
      gh<_i371.ReminderSettingsLocalDataSource>(),
      gh<_i993.NotificationsDataSource>(),
    ),
  );
  gh.factory<_i382.GetThemePreference>(
    () => _i382.GetThemePreference(gh<_i910.SettingsRepository>()),
  );
  gh.factory<_i193.SaveThemePreference>(
    () => _i193.SaveThemePreference(gh<_i910.SettingsRepository>()),
  );
  gh.factory<_i544.ImagePickerDataSource>(
    () => _i544.ImagePickerDataSource(gh<_i183.ImagePicker>()),
  );
  gh.factory<_i212.ActivitiesRepository>(
    () => _i639.ActivitiesRepositoryImpl(gh<_i760.ActivitiesLocalDataSource>()),
  );
  gh.factory<_i680.PhotosRepository>(
    () => _i1059.PhotosRepositoryImpl(
      gh<_i593.PhotosLocalDataSource>(),
      gh<_i294.PhotoFilesDataSource>(),
      gh<_i544.ImagePickerDataSource>(),
      gh<_i770.InterruptedPhotosLocalDataSource>(),
    ),
  );
  gh.factory<_i944.GetReminderSettings>(
    () => _i944.GetReminderSettings(gh<_i974.RemindersRepository>()),
  );
  gh.factory<_i694.ReminderPermission>(
    () => _i694.ReminderPermission(gh<_i974.RemindersRepository>()),
  );
  gh.factory<_i550.SaveReminderSettings>(
    () => _i550.SaveReminderSettings(gh<_i974.RemindersRepository>()),
  );
  gh.factory<_i52.ScheduleReminders>(
    () => _i52.ScheduleReminders(gh<_i974.RemindersRepository>()),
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
  gh.factory<_i26.DisciplinesRepository>(
    () => _i517.DisciplinesRepositoryImpl(
      gh<_i507.DisciplinesLocalDataSource>(),
      gh<_i294.PhotoFilesDataSource>(),
    ),
  );
  gh.factory<_i572.AddDiscipline>(
    () => _i572.AddDiscipline(gh<_i26.DisciplinesRepository>()),
  );
  gh.factory<_i258.DeleteDiscipline>(
    () => _i258.DeleteDiscipline(gh<_i26.DisciplinesRepository>()),
  );
  gh.factory<_i679.GetDisciplines>(
    () => _i679.GetDisciplines(gh<_i26.DisciplinesRepository>()),
  );
  gh.factory<_i667.UpdateDiscipline>(
    () => _i667.UpdateDiscipline(gh<_i26.DisciplinesRepository>()),
  );
  gh.factory<_i755.WatchDisciplines>(
    () => _i755.WatchDisciplines(gh<_i26.DisciplinesRepository>()),
  );
  gh.factory<_i787.AddPhotos>(
    () => _i787.AddPhotos(gh<_i680.PhotosRepository>()),
  );
  gh.factory<_i705.ChangePhotoDate>(
    () => _i705.ChangePhotoDate(gh<_i680.PhotosRepository>()),
  );
  gh.factory<_i945.DeletePhoto>(
    () => _i945.DeletePhoto(gh<_i680.PhotosRepository>()),
  );
  gh.factory<_i1032.RecoverPhotos>(
    () => _i1032.RecoverPhotos(gh<_i680.PhotosRepository>()),
  );
  gh.factory<_i466.WatchPhotoCounts>(
    () => _i466.WatchPhotoCounts(gh<_i680.PhotosRepository>()),
  );
  gh.factory<_i971.WatchPhotos>(
    () => _i971.WatchPhotos(gh<_i680.PhotosRepository>()),
  );
  gh.factory<_i347.SaveSyllabusActivities>(
    () => _i347.SaveSyllabusActivities(
      gh<_i26.DisciplinesRepository>(),
      gh<_i212.ActivitiesRepository>(),
    ),
  );
  return getIt;
}

class _$PreferencesModule extends _i774.PreferencesModule {}

class _$DriftModule extends _i248.DriftModule {}

class _$ImagePickerModule extends _i587.ImagePickerModule {}

class _$NotificationsModule extends _i1014.NotificationsModule {}
