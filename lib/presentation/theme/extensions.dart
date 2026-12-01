import 'package:flutter/material.dart';
import 'package:semestrefacil/presentation/theme/color_scheme/app_color_scheme.dart';
import 'package:semestrefacil/presentation/theme/typography/app_typography_scheme.dart';

extension ColorSchemeExt on BuildContext {
  AppColorScheme get colors => AppColorScheme.of(this);
}

extension TypographySchemeExt on BuildContext {
  AppTypographyScheme get typography => AppTypographyScheme.of(this);
}

extension AppDarkModeExt on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
