import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/settings/models/theme_preference.dart';
import '../../../domain/settings/use_cases/get_theme_preference.dart';
import '../../../domain/settings/use_cases/save_theme_preference.dart';

part 'main_event.dart';
part 'main_state.dart';

class MainBloc extends Bloc<MainEvent, MainState> {
  final SaveThemePreference _saveThemePreference;

  MainBloc(GetThemePreference getThemePreference, this._saveThemePreference)
    : super(MainState(themePreference: getThemePreference())) {
    on<ChangeThemePreference>((event, emit) async {
      await _saveThemePreference(event.themePreference);
      emit(state.copyWith(themePreference: event.themePreference));
    });
  }
}
