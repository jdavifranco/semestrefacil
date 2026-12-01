import 'package:flutter/material.dart';

class AppTypographyScheme extends ThemeExtension<AppTypographyScheme> {
  static AppTypographyScheme of(BuildContext context) {
    return Theme.of(context).extension<AppTypographyScheme>()!;
  }

  final TextStyle appBarTitle;
  final TextStyle headline;
  final TextStyle title;
  final TextStyle subtitle;
  final TextStyle body;
  final TextStyle caption;
  final TextStyle button;

  const AppTypographyScheme({
    required this.appBarTitle,
    required this.headline,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.caption,
    required this.button,
  });

  @override
  AppTypographyScheme copyWith({
    TextStyle? appBarTitle,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? subtitle,
    TextStyle? body,
    TextStyle? caption,
    TextStyle? button,
  }) {
    return AppTypographyScheme(
      appBarTitle: appBarTitle ?? this.appBarTitle,
      headline: headline ?? this.headline,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      body: body ?? this.body,
      caption: caption ?? this.caption,
      button: button ?? this.button,
    );
  }

  @override
  AppTypographyScheme lerp(
    ThemeExtension<AppTypographyScheme>? other,
    double t,
  ) {
    if (other is! AppTypographyScheme) return this;
    return AppTypographyScheme(
      appBarTitle: TextStyle.lerp(appBarTitle, other.appBarTitle, t)!,
      headline: TextStyle.lerp(headline, other.headline, t)!,
      title: TextStyle.lerp(title, other.title, t)!,
      subtitle: TextStyle.lerp(subtitle, other.subtitle, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
      button: TextStyle.lerp(button, other.button, t)!,
    );
  }
}
