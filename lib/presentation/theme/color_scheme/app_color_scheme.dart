import 'package:flutter/material.dart';

class AppColorScheme extends ThemeExtension<AppColorScheme> {
  static AppColorScheme of(BuildContext context) {
    return Theme.of(context).extension<AppColorScheme>()!;
  }

  final Color primary;
  final Color primaryDark;
  final Color primaryLight;
  final Color onPrimary;
  final Color secondary;
  final Color secondaryDark;
  final Color secondaryLight;
  final Color onSecondary;
  final Color textPrimary;
  final Color textSecondary;
  final Color backgroundColor;
  final Color surfaceColor;
  final Color cardDimColor;
  final Color borderColor;
  final Color inputBorderColor;
  final Color shadowColor;
  final Color dialogBarrier;
  final Color error;
  final Color onError;
  final Color success;
  final Color warning;
  final List<Color> disciplineColors;

  const AppColorScheme({
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.onPrimary,
    required this.secondary,
    required this.secondaryDark,
    required this.secondaryLight,
    required this.onSecondary,
    required this.textPrimary,
    required this.textSecondary,
    required this.backgroundColor,
    required this.surfaceColor,
    required this.cardDimColor,
    required this.borderColor,
    required this.inputBorderColor,
    required this.shadowColor,
    required this.dialogBarrier,
    required this.error,
    required this.onError,
    required this.success,
    required this.warning,
    required this.disciplineColors,
  });

  /// Wraps around, so any number of disciplines gets a color.
  Color disciplineColor(int index) {
    return disciplineColors[index % disciplineColors.length];
  }

  @override
  AppColorScheme copyWith({
    Color? primary,
    Color? primaryDark,
    Color? primaryLight,
    Color? onPrimary,
    Color? secondary,
    Color? secondaryDark,
    Color? secondaryLight,
    Color? onSecondary,
    Color? textPrimary,
    Color? textSecondary,
    Color? backgroundColor,
    Color? surfaceColor,
    Color? cardDimColor,
    Color? borderColor,
    Color? inputBorderColor,
    Color? shadowColor,
    Color? dialogBarrier,
    Color? error,
    Color? onError,
    Color? success,
    Color? warning,
    List<Color>? disciplineColors,
  }) {
    return AppColorScheme(
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      primaryLight: primaryLight ?? this.primaryLight,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      secondaryDark: secondaryDark ?? this.secondaryDark,
      secondaryLight: secondaryLight ?? this.secondaryLight,
      onSecondary: onSecondary ?? this.onSecondary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      cardDimColor: cardDimColor ?? this.cardDimColor,
      borderColor: borderColor ?? this.borderColor,
      inputBorderColor: inputBorderColor ?? this.inputBorderColor,
      shadowColor: shadowColor ?? this.shadowColor,
      dialogBarrier: dialogBarrier ?? this.dialogBarrier,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      disciplineColors: disciplineColors ?? this.disciplineColors,
    );
  }

  @override
  AppColorScheme lerp(ThemeExtension<AppColorScheme>? other, double t) {
    if (other is! AppColorScheme) return this;
    return AppColorScheme(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryDark: Color.lerp(secondaryDark, other.secondaryDark, t)!,
      secondaryLight: Color.lerp(secondaryLight, other.secondaryLight, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t)!,
      surfaceColor: Color.lerp(surfaceColor, other.surfaceColor, t)!,
      cardDimColor: Color.lerp(cardDimColor, other.cardDimColor, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      inputBorderColor: Color.lerp(
        inputBorderColor,
        other.inputBorderColor,
        t,
      )!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      dialogBarrier: Color.lerp(dialogBarrier, other.dialogBarrier, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      disciplineColors: [
        for (final (index, color) in disciplineColors.indexed)
          Color.lerp(color, other.disciplineColor(index), t)!,
      ],
    );
  }
}
