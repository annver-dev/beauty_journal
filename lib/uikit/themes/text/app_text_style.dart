import 'package:flutter/painting.dart';
import 'package:focus/uikit/themes/colors/app_colors.dart';

const _fontFamily = 'DMSans';

/// Стили текстов на основе фигмы.
enum AppTextStyle {
  largeTitle(
    TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.125,
      fontFamily: _fontFamily,
    ),
  ),
  title(
    TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      height: 1.2,
      fontFamily: _fontFamily,
    ),
  ),
  subtitle(
    TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.33,
      fontFamily: _fontFamily,
      color: AppColors.taupeText,
    ),
  ),
  textMedium(
    TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w500,
      height: 1.25,
      fontFamily: _fontFamily,
      color: AppColors.espressoText,
    ),
  ),
  text(
    TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.25,
      fontFamily: _fontFamily,
      color: AppColors.espressoText,
    ),
  ),
  smallBold(
    TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 1.29,
      fontFamily: _fontFamily,
    ),
  ),
  small(
    TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.29,
      fontFamily: _fontFamily,
    ),
  ),
  superSmallMedium(
    TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.33,
      fontFamily: _fontFamily,
    ),
  ),
  superSmall(
    TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.33,
      fontFamily: _fontFamily,
    ),
  ),
  extraSmall(
    TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w400,
      height: 1.33,
      fontFamily: _fontFamily,
    ),
  ),
  button(
    TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.3,
      height: 1.29,
      fontFamily: _fontFamily,
    ),
  );

  /// Text style value.
  final TextStyle value;

  const AppTextStyle(this.value);

  /// Copy with method to create a modified copy of the text style
  TextStyle copyWith({
    Color? color,
    Color? backgroundColor,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    double? wordSpacing,
    TextBaseline? textBaseline,
    double? height,
    Locale? locale,
    Paint? foreground,
    Paint? background,
    List<Shadow>? shadows,
    List<FontFeature>? fontFeatures,
    TextDecoration? decoration,
    Color? decorationColor,
    TextDecorationStyle? decorationStyle,
    double? decorationThickness,
  }) {
    return value.copyWith(
      color: color,
      backgroundColor: backgroundColor,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
      textBaseline: textBaseline,
      height: height,
      locale: locale,
      foreground: foreground,
      background: background,
      shadows: shadows,
      fontFeatures: fontFeatures,
      decoration: decoration,
      decorationColor: decorationColor,
      decorationStyle: decorationStyle,
      decorationThickness: decorationThickness,
    );
  }
}
