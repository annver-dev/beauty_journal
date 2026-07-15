// ignore_for_file: avoid-non-null-assertion

import 'package:flutter/material.dart';
import 'package:focus/uikit/themes/text/app_text_style.dart';

/// {@template app_text_theme.class}
/// Тема для текстов приложения.
/// {@endtemplate}
class AppTextTheme extends ThemeExtension<AppTextTheme> {
  /// Возвращает тему из контекста.
  static AppTextTheme of(BuildContext context) {
    return Theme.of(context).extension<AppTextTheme>() ??
        _throwThemeNotFound(context);
  }

  final TextStyle button;
  final TextStyle buttonContrast;
  final TextStyle largeTitle;
  final TextStyle small;
  final TextStyle smallSecondary;
  final TextStyle smallBold;
  final TextStyle subtitle;
  final TextStyle subtitleSecondary;
  final TextStyle superSmall;
  final TextStyle superSmallMedium;
  final TextStyle superSmallMediumSecondary;
  final TextStyle extraSmall;
  final TextStyle text;
  final TextStyle textSecondary;
  final TextStyle textInactive;
  final TextStyle textMedium;
  final TextStyle title;
  final TextStyle inputHint;
  final TextStyle inputLabel;
  final TextStyle snackBarContent;
  final TextStyle appBarTitle;
  final TextStyle tabLabel;
  final TextStyle tabUnselectedLabel;
  final TextStyle bottomNavSelectedLabel;
  final TextStyle bottomNavUnselectedLabel;

  const AppTextTheme._({
    required this.largeTitle,
    required this.title,
    required this.subtitle,
    required this.subtitleSecondary,
    required this.textMedium,
    required this.text,
    required this.textSecondary,
    required this.textInactive,
    required this.smallBold,
    required this.small,
    required this.smallSecondary,
    required this.superSmallMedium,
    required this.superSmallMediumSecondary,
    required this.superSmall,
    required this.extraSmall,
    required this.button,
    required this.buttonContrast,
    required this.inputHint,
    required this.inputLabel,
    required this.snackBarContent,
    required this.appBarTitle,
    required this.tabLabel,
    required this.tabUnselectedLabel,
    required this.bottomNavSelectedLabel,
    required this.bottomNavUnselectedLabel,
  });

  /// {@macro app_text_theme.class}
  AppTextTheme.base()
    : largeTitle = AppTextStyle.largeTitle.value,
      title = AppTextStyle.title.value,
      subtitle = AppTextStyle.subtitle.value,
      subtitleSecondary = AppTextStyle.subtitle.value,
      textMedium = AppTextStyle.textMedium.value,
      text = AppTextStyle.text.value,
      textSecondary = AppTextStyle.text.value,
      textInactive = AppTextStyle.text.value,
      smallBold = AppTextStyle.smallBold.value,
      small = AppTextStyle.small.value,
      smallSecondary = AppTextStyle.small.value,
      superSmallMedium = AppTextStyle.superSmallMedium.value,
      superSmallMediumSecondary = AppTextStyle.superSmallMedium.value,
      superSmall = AppTextStyle.superSmall.value,
      extraSmall = AppTextStyle.extraSmall.value,
      button = AppTextStyle.button.value,
      buttonContrast = AppTextStyle.button.value,
      inputHint = AppTextStyle.small.value,
      inputLabel = AppTextStyle.subtitle.value,
      snackBarContent = AppTextStyle.subtitle.value,
      appBarTitle = AppTextStyle.title.value,
      tabLabel = AppTextStyle.text.value,
      tabUnselectedLabel = AppTextStyle.text.value,
      bottomNavSelectedLabel = AppTextStyle.smallBold.value,
      bottomNavUnselectedLabel = AppTextStyle.extraSmall.value;

  /// @nodoc.
  @override
  AppTextTheme copyWith({
    TextStyle? largeTitle,
    TextStyle? title,
    TextStyle? subtitle,
    TextStyle? subtitleSecondary,
    TextStyle? textMedium,
    TextStyle? text,
    TextStyle? textSecondary,
    TextStyle? textInactive,
    TextStyle? smallBold,
    TextStyle? small,
    TextStyle? smallSecondary,
    TextStyle? superSmallMedium,
    TextStyle? superSmallMediumSecondary,
    TextStyle? superSmall,
    TextStyle? extraSmall,
    TextStyle? button,
    TextStyle? buttonContrast,
    TextStyle? inputHint,
    TextStyle? inputLabel,
    TextStyle? snackBarContent,
    TextStyle? appBarTitle,
    TextStyle? tabLabel,
    TextStyle? tabUnselectedLabel,
    TextStyle? bottomNavSelectedLabel,
    TextStyle? bottomNavUnselectedLabel,
  }) {
    return AppTextTheme._(
      largeTitle: largeTitle ?? this.largeTitle,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      subtitleSecondary: subtitleSecondary ?? this.subtitleSecondary,
      textMedium: textMedium ?? this.textMedium,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      textInactive: textInactive ?? this.textInactive,
      smallBold: smallBold ?? this.smallBold,
      small: small ?? this.small,
      smallSecondary: smallSecondary ?? this.smallSecondary,
      superSmallMedium: superSmallMedium ?? this.superSmallMedium,
      superSmall: superSmall ?? this.superSmall,
      extraSmall: extraSmall ?? this.extraSmall,
      button: button ?? this.button,
      buttonContrast: buttonContrast ?? this.buttonContrast,
      inputHint: inputHint ?? this.inputHint,
      inputLabel: inputLabel ?? this.inputLabel,
      snackBarContent: snackBarContent ?? this.snackBarContent,
      appBarTitle: appBarTitle ?? this.appBarTitle,
      tabLabel: tabLabel ?? this.tabLabel,
      tabUnselectedLabel: tabUnselectedLabel ?? this.tabUnselectedLabel,
      bottomNavSelectedLabel:
          bottomNavSelectedLabel ?? this.bottomNavSelectedLabel,
      bottomNavUnselectedLabel:
          bottomNavUnselectedLabel ?? this.bottomNavUnselectedLabel,
      superSmallMediumSecondary:
          superSmallMediumSecondary ?? this.superSmallMediumSecondary,
    );
  }

  @override
  ThemeExtension<AppTextTheme> lerp(
    ThemeExtension<AppTextTheme>? other,
    double t,
  ) {
    if (other is! AppTextTheme) {
      return this;
    }

    return AppTextTheme._(
      largeTitle: TextStyle.lerp(largeTitle, other.largeTitle, t)!,
      title: TextStyle.lerp(title, other.title, t)!,
      subtitle: TextStyle.lerp(subtitle, other.subtitle, t)!,
      subtitleSecondary:
          TextStyle.lerp(subtitleSecondary, other.subtitleSecondary, t)!,
      textMedium: TextStyle.lerp(textMedium, other.textMedium, t)!,
      text: TextStyle.lerp(text, other.text, t)!,
      textSecondary: TextStyle.lerp(textSecondary, other.textSecondary, t)!,
      textInactive: TextStyle.lerp(textInactive, other.textInactive, t)!,
      smallBold: TextStyle.lerp(smallBold, other.smallBold, t)!,
      small: TextStyle.lerp(small, other.small, t)!,
      smallSecondary: TextStyle.lerp(smallSecondary, other.smallSecondary, t)!,
      superSmallMedium:
          TextStyle.lerp(superSmallMedium, other.superSmallMedium, t)!,
      superSmall: TextStyle.lerp(superSmall, other.superSmall, t)!,
      extraSmall: TextStyle.lerp(extraSmall, other.extraSmall, t)!,
      button: TextStyle.lerp(button, other.button, t)!,
      buttonContrast: TextStyle.lerp(buttonContrast, other.buttonContrast, t)!,
      inputHint: TextStyle.lerp(inputHint, other.inputHint, t)!,
      inputLabel: TextStyle.lerp(inputLabel, other.inputLabel, t)!,
      snackBarContent:
          TextStyle.lerp(snackBarContent, other.snackBarContent, t)!,
      appBarTitle: TextStyle.lerp(appBarTitle, other.appBarTitle, t)!,
      tabLabel: TextStyle.lerp(tabLabel, other.tabLabel, t)!,
      tabUnselectedLabel:
          TextStyle.lerp(tabUnselectedLabel, other.tabUnselectedLabel, t)!,
      bottomNavSelectedLabel:
          TextStyle.lerp(
            bottomNavSelectedLabel,
            other.bottomNavSelectedLabel,
            t,
          )!,
      bottomNavUnselectedLabel:
          TextStyle.lerp(
            bottomNavUnselectedLabel,
            other.bottomNavUnselectedLabel,
            t,
          )!,
      superSmallMediumSecondary:
          TextStyle.lerp(
            superSmallMediumSecondary,
            other.superSmallMediumSecondary,
            t,
          )!,
    );
  }
}

Never _throwThemeNotFound(BuildContext context) =>
    throw Exception('$AppTextTheme not found in $context');
