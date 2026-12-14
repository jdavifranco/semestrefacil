import 'package:flutter/material.dart';
import 'package:semestrefacil/presentation/theme/app_colors.dart';
import 'package:semestrefacil/presentation/theme/color_scheme/app_color_scheme.dart';
import 'package:semestrefacil/presentation/theme/typography/app_typography_scheme.dart';
import 'package:semestrefacil/presentation/theme/typography/font_families.dart';

// Light theme color scheme
const appColorLightScheme = AppColorScheme(
  primary: AppColors.primaryColor,
  primaryDark: AppColors.primaryDark,
  primaryLight: AppColors.primaryLight,
  onPrimary: Colors.white,
  secondary: AppColors.accentColor,
  secondaryDark: AppColors.accentDark,
  secondaryLight: AppColors.accentLight,
  onSecondary: AppColors.textPrimary,
  textPrimary: AppColors.textPrimary,
  textSecondary: AppColors.textSecondary,
  backgroundColor: AppColors.backgroundColor,
  surfaceColor: AppColors.surfaceColor,
  cardDimColor: AppColors.cardDimColor,
  borderColor: AppColors.borderColor,
  inputBorderColor: AppColors.inputBorderColor,
  shadowColor: AppColors.shadowColor,
  dialogBarrier: AppColors.dialogBarrier,
  error: AppColors.errorColor,
  onError: Colors.white,
  success: AppColors.successColor,
  warning: AppColors.warningColor,
  disciplineColors: AppColors.disciplineColors,
);

// Dark theme color scheme
const appColorDarkScheme = AppColorScheme(
  primary: AppColors.primaryLight,
  primaryDark: AppColors.primaryDark,
  primaryLight: AppColors.primaryLight,
  onPrimary: AppColors.textPrimary,
  secondary: AppColors.accentColor,
  secondaryDark: AppColors.accentDark,
  secondaryLight: AppColors.accentLight,
  onSecondary: AppColors.textPrimary,
  textPrimary: AppColors.darkTextPrimary,
  textSecondary: AppColors.darkTextSecondary,
  backgroundColor: AppColors.darkBackgroundColor,
  surfaceColor: AppColors.darkSurfaceColor,
  cardDimColor: AppColors.darkCardDimColor,
  borderColor: AppColors.darkBorderColor,
  inputBorderColor: AppColors.darkInputBorderColor,
  shadowColor: AppColors.darkShadowColor,
  dialogBarrier: AppColors.darkDialogBarrier,
  error: AppColors.darkErrorColor,
  onError: AppColors.textPrimary,
  success: AppColors.darkSuccessColor,
  warning: AppColors.darkWarningColor,
  disciplineColors: AppColors.darkDisciplineColors,
);

class AppTheme {
  AppTheme._();

  static final ThemeData lightTheme = _build(
    Brightness.light,
    appColorLightScheme,
  );

  static final ThemeData darkTheme = _build(
    Brightness.dark,
    appColorDarkScheme,
  );

  static AppTypographyScheme _typography(AppColorScheme colors) {
    return AppTypographyScheme(
      appBarTitle: TextStyle(
        color: colors.textPrimary,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        fontFamily: FontFamilies.ubuntu,
      ),
      headline: TextStyle(
        color: colors.textPrimary,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        height: 1.15,
        fontFamily: FontFamilies.ubuntu,
      ),
      title: TextStyle(
        color: colors.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        fontFamily: FontFamilies.ubuntu,
      ),
      subtitle: TextStyle(
        color: colors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        fontFamily: FontFamilies.ubuntu,
      ),
      body: TextStyle(
        color: colors.textPrimary,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.4,
        fontFamily: FontFamilies.ubuntu,
      ),
      caption: TextStyle(
        color: colors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.35,
        fontFamily: FontFamilies.ubuntu,
      ),
      // No color: each button supplies its own foreground.
      button: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        fontFamily: FontFamilies.ubuntu,
      ),
    );
  }

  static ThemeData _build(Brightness brightness, AppColorScheme colors) {
    final typography = _typography(colors);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: FontFamilies.ubuntu,
      scaffoldBackgroundColor: colors.backgroundColor,
      primaryColor: colors.primary,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.primary,
        onPrimary: colors.onPrimary,
        secondary: colors.secondary,
        onSecondary: colors.onSecondary,
        surface: colors.surfaceColor,
        onSurface: colors.textPrimary,
        onSurfaceVariant: colors.textSecondary,
        error: colors.error,
        onError: colors.onError,
        outline: colors.inputBorderColor,
        outlineVariant: colors.borderColor,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.backgroundColor,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: typography.appBarTitle,
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceColor,
        elevation: 2,
        shadowColor: colors.shadowColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.borderColor),
        ),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.secondary,
        foregroundColor: colors.onSecondary,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surfaceColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: colors.primary.withValues(alpha: 0.16),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? typography.caption.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                )
              : typography.caption.copyWith(fontWeight: FontWeight.w500),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceColor,
        barrierColor: colors.dialogBarrier,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 24,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: _inputBorder(colors.inputBorderColor),
        enabledBorder: _inputBorder(colors.inputBorderColor),
        focusedBorder: _inputBorder(colors.primary, width: 1.5),
        filled: true,
        fillColor: colors.backgroundColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary,
          textStyle: typography.button,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: typography.button,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.inputBorderColor),
        ),
      ),
      chipTheme: ChipThemeData(
        showCheckmark: false,
        backgroundColor: Colors.transparent,
        selectedColor: colors.primary,
        labelStyle: typography.caption.copyWith(
          fontWeight: FontWeight.w500,
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colors.onPrimary
                : colors.textPrimary,
          ),
        ),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.inputBorderColor,
          ),
        ),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          side: BorderSide(color: colors.inputBorderColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: typography.button,
        ),
      ),
      extensions: [colors, typography],
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
