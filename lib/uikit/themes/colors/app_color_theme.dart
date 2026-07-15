import 'package:flutter/material.dart';
import 'package:focus/uikit/themes/colors/app_colors.dart';

@immutable
class AppColorTheme extends ThemeExtension<AppColorTheme> {
  /// Returns [AppColorTheme] from [context].
  static AppColorTheme of(BuildContext context) =>
      Theme.of(context).extension<AppColorTheme>() ??
      _throwThemeNotFound(context);

  final Color accent;
  final Color background;
  final Color backgroundLight;
  final Color divider;
  final Color error;
  final Color icon;
  final Color inactive;
  final Color inactiveVariant;
  final Color accentDark;
  final Color neutralWhite;
  final Color scaffold;
  final Color secondary;
  final Color secondaryVariant;
  final Color surface;
  final Color textInactive;
  final Color textPrimary;
  final Color textSecondary;
  final Color textSecondaryVariant;
  final Color calendarPhone;

  const AppColorTheme._({
    required this.scaffold,
    required this.background,
    required this.backgroundLight,
    required this.surface,
    required this.accent,
    required this.error,
    required this.inactive,
    required this.inactiveVariant,
    required this.accentDark,
    required this.secondary,
    required this.secondaryVariant,
    required this.divider,
    required this.icon,
    required this.neutralWhite,
    required this.textPrimary,
    required this.textSecondary,
    required this.textSecondaryVariant,
    required this.textInactive,
    required this.calendarPhone,
  });

  const AppColorTheme.dark()
    : scaffold = AppColors.neonBlack,
      background = AppColors.neonBlack,
      backgroundLight = AppColors.neonDarkGrey,
      surface = AppColors.neonDarkGrey,
      accent = AppColors.dustyRose,
      accentDark = AppColors.cherryRed,
      error = AppColors.cherryRed,
      inactive = AppColors.roseBeige,
      inactiveVariant = AppColors.neonMediumGrey,
      secondary = AppColors.dustyRose,
      secondaryVariant = AppColors.roseBeige,
      divider = AppColors.borderDivider,
      icon = AppColors.creamSurface,
      neutralWhite = AppColors.neonWhite,
      textPrimary = AppColors.neonWhite,
      textSecondary = AppColors.neonSecondaryText,
      textSecondaryVariant = AppColors.neonSecondaryText,
      textInactive = AppColors.neonGreyCard,
      calendarPhone = AppColors.neonDarkGrey;

  const AppColorTheme.light()
    : scaffold = AppColors.softLatte,
      background = AppColors.softLatte,
      backgroundLight = AppColors.taupeSurface,
      surface = AppColors.creamSurface,
      accent = AppColors.dustyRose,
      accentDark = AppColors.cherryRed,
      error = AppColors.cherryRed,
      inactive = AppColors.roseBeige,
      inactiveVariant = AppColors.taupeSurface,
      secondary = AppColors.dustyRose,
      secondaryVariant = AppColors.roseBeige,
      divider = AppColors.borderDivider,
      icon = AppColors.dustyRose,
      neutralWhite = AppColors.creamSurface,
      textPrimary = AppColors.espressoText,
      textSecondary = AppColors.taupeText,
      textSecondaryVariant = AppColors.taupeText,
      textInactive = AppColors.taupeText,
      calendarPhone = AppColors.taupeSurface;

  @override
  ThemeExtension<AppColorTheme> copyWith({
    Color? scaffold,
    Color? background,
    Color? surface,
    Color? accent,
    Color? accentDark,
    Color? error,
    Color? inactive,
    Color? inactiveVariant,
    Color? secondary,
    Color? secondaryVariant,
    Color? divider,
    Color? icon,
    Color? neutralWhite,
    Color? textPrimary,
    Color? textSecondary,
    Color? textSecondaryVariant,
    Color? textInactive,
    Color? calendarPhone,
  }) {
    return AppColorTheme._(
      scaffold: scaffold ?? this.scaffold,
      background: background ?? this.background,
      backgroundLight: backgroundLight,
      surface: surface ?? this.surface,
      accent: accent ?? this.accent,
      accentDark: accentDark ?? this.accentDark,
      error: error ?? this.error,
      inactive: inactive ?? this.inactive,
      inactiveVariant: inactiveVariant ?? this.inactiveVariant,
      secondary: secondary ?? this.secondary,
      secondaryVariant: secondaryVariant ?? this.secondaryVariant,
      divider: divider ?? this.divider,
      icon: icon ?? this.icon,
      neutralWhite: neutralWhite ?? this.neutralWhite,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textSecondaryVariant: textSecondaryVariant ?? this.textSecondaryVariant,
      textInactive: textInactive ?? this.textInactive,
      calendarPhone: calendarPhone ?? this.calendarPhone,
    );
  }

  @override
  ThemeExtension<AppColorTheme> lerp(
    ThemeExtension<AppColorTheme>? other,
    double t,
  ) {
    if (other is! AppColorTheme) {
      return this;
    }

    return AppColorTheme._(
      scaffold: Color.lerp(scaffold, other.scaffold, t)!,
      background: Color.lerp(background, other.background, t)!,
      backgroundLight: Color.lerp(backgroundLight, other.backgroundLight, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentDark: Color.lerp(accentDark, other.accentDark, t)!,
      error: Color.lerp(error, other.error, t)!,
      inactive: Color.lerp(inactive, other.inactive, t)!,
      inactiveVariant: Color.lerp(inactiveVariant, other.inactiveVariant, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryVariant:
          Color.lerp(secondaryVariant, other.secondaryVariant, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      icon: Color.lerp(icon, other.icon, t)!,
      neutralWhite: Color.lerp(neutralWhite, other.neutralWhite, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textSecondaryVariant:
          Color.lerp(textSecondaryVariant, other.textSecondaryVariant, t)!,
      textInactive: Color.lerp(textInactive, other.textInactive, t)!,
      calendarPhone: Color.lerp(calendarPhone, other.calendarPhone, t)!,
    );
  }
}

Never _throwThemeNotFound(BuildContext context) =>
    throw Exception('$AppColorTheme not found in $context');
