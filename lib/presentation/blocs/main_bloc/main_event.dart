part of 'main_bloc.dart';

sealed class MainEvent {}

class ChangeThemePreference extends MainEvent {
  final ThemePreference themePreference;

  ChangeThemePreference(this.themePreference);
}
