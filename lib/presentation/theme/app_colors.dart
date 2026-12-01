import 'package:flutter/material.dart';

/// Raw palette. Widgets should not read from here: use `context.colors`, which
/// resolves to the right value for the current theme.
class AppColors {
  AppColors._();

  // Brand colors — chalkboard green and highlighter amber
  static const Color primaryColor = Color(0xFF1B6B57);
  static const Color primaryDark = Color(0xFF0F4739);
  static const Color primaryLight = Color(0xFF7FD4BC);

  static const Color accentColor = Color(0xFFF2A91E);
  static const Color accentDark = Color(0xFFB45309);
  static const Color accentLight = Color(0xFFFFD77A);

  // Semantic colors
  static const Color errorColor = Color(0xFFD92D20);
  static const Color successColor = Color(0xFF15803D);
  static const Color warningColor = Color(0xFFB45309);
  static const Color darkErrorColor = Color(0xFFF97066);
  static const Color darkSuccessColor = Color(0xFF4ADE80);
  static const Color darkWarningColor = Color(0xFFFBBF24);

  // Discipline tabs: one hue per slot, same order in both themes
  static const List<Color> disciplineColors = [
    Color(0xFF1B6B57),
    Color(0xFF2B5FB3),
    Color(0xFFA63D40),
    Color(0xFF7A3E8E),
    Color(0xFF8A5A0B),
    Color(0xFF0E6E83),
  ];
  static const List<Color> darkDisciplineColors = [
    Color(0xFF7FD4BC),
    Color(0xFF93BDF7),
    Color(0xFFF2A0A0),
    Color(0xFFD9A8EA),
    Color(0xFFE8C07A),
    Color(0xFF7FCFE3),
  ];

  // Light theme
  static const Color backgroundColor = Color(0xFFF7F9F8);
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color cardDimColor = Color(0xFFEDF2F0);
  static const Color borderColor = Color(0x1A10291F);
  static const Color inputBorderColor = Color(0x3310291F);
  static const Color shadowColor = Color(0x1410291F);
  static const Color dialogBarrier = Color(0x6610291F);
  static const Color textPrimary = Color(0xFF10291F);
  static const Color textSecondary = Color(0xFF5B6F67);

  // Dark theme
  static const Color darkBackgroundColor = Color(0xFF111917);
  static const Color darkSurfaceColor = Color(0xFF1A2522);
  static const Color darkCardDimColor = Color(0xFF24322E);
  static const Color darkBorderColor = Color(0x1AFFFFFF);
  static const Color darkInputBorderColor = Color(0x2AFFFFFF);
  static const Color darkShadowColor = Color(0x33000000);
  static const Color darkDialogBarrier = Color(0x80000000);
  static const Color darkTextPrimary = Color(0xFFF4F8F6);
  static const Color darkTextSecondary = Color(0xFFA3B5AE);
}
