part of 'main_bloc.dart';

class MainState {
  final ThemePreference themePreference;

  const MainState({required this.themePreference});

  ThemeMode get themeMode => switch (themePreference) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };

  MainState copyWith({ThemePreference? themePreference}) {
    return MainState(themePreference: themePreference ?? this.themePreference);
  }
}
