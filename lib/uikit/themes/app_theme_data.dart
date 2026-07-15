import 'package:flutter/material.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';

/// Class of the app themes data.
abstract class AppThemeData {
  static const _darkColorTheme = AppColorTheme.dark();
  static const _lightColorTheme = AppColorTheme.light();

  static AppTextTheme _createTextTheme(
    AppColorTheme colors, {
    required bool isDark,
  }) {
    final base = AppTextTheme.base();
    return base.copyWith(
      largeTitle: base.largeTitle.copyWith(color: colors.textPrimary),
      title: base.title.copyWith(color: colors.textPrimary),
      subtitle: base.subtitle.copyWith(
        color: isDark ? colors.textInactive : colors.textSecondary,
      ),
      textMedium: base.textMedium.copyWith(color: colors.textPrimary),
      text: base.text.copyWith(color: colors.textPrimary),
      textSecondary: base.textSecondary.copyWith(color: colors.textSecondary),
      textInactive: base.textInactive.copyWith(color: colors.textInactive),
      smallBold: base.smallBold.copyWith(color: colors.textPrimary),
      small: base.small.copyWith(color: colors.textPrimary),
      smallSecondary: base.smallSecondary.copyWith(color: colors.textSecondary),
      superSmallMedium: base.superSmallMedium.copyWith(
        color: colors.textPrimary,
      ),
      superSmallMediumSecondary: base.superSmallMediumSecondary.copyWith(
        color: colors.textSecondary,
      ),
      superSmall: base.superSmall.copyWith(color: colors.textPrimary),
      extraSmall: base.extraSmall.copyWith(color: colors.textPrimary),
      button: base.button.copyWith(
        color:
            colors.accent.computeLuminance() > 0.5
                ? colors.textPrimary
                : colors.neutralWhite,
      ),
      buttonContrast: base.buttonContrast.copyWith(
        color:
            colors.accent.computeLuminance() > 0.5
                ? colors.textPrimary
                : colors.neutralWhite,
      ),
      inputHint: base.inputHint.copyWith(
        color: isDark ? colors.neutralWhite : colors.textSecondary,
      ),
      inputLabel: base.inputLabel.copyWith(
        color: isDark ? colors.inactive : colors.textPrimary,
      ),
      snackBarContent: base.snackBarContent.copyWith(
        color:
            colors.background.computeLuminance() > 0.5
                ? Colors.black
                : colors.scaffold,
      ),
      appBarTitle: base.appBarTitle.copyWith(color: colors.textPrimary),
      tabLabel: base.tabLabel.copyWith(
        color:
            colors.accent.computeLuminance() > 0.5
                ? colors.textPrimary
                : colors.neutralWhite,
      ),
      tabUnselectedLabel: base.tabUnselectedLabel.copyWith(
        color: colors.inactive,
      ),
      bottomNavSelectedLabel: base.bottomNavSelectedLabel.copyWith(
        color: colors.textPrimary,
      ),
      bottomNavUnselectedLabel: base.bottomNavUnselectedLabel.copyWith(
        color: colors.textPrimary.withOpacity(0.5),
      ),
    );
  }

  static final _darkTextTheme = _createTextTheme(_darkColorTheme, isDark: true);
  static final _lightTextTheme = _createTextTheme(
    _lightColorTheme,
    isDark: false,
  );

  static double bottomNavSelectedLabelFontSize(BuildContext context) {
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    if (shortestSide <= 360) return 14;
    if (shortestSide <= 400) return 14;
    return 16;
  }

  static double bottomNavUnselectedLabelFontSize(BuildContext context) {
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    if (shortestSide <= 360) return 12;
    if (shortestSide <= 400) return 12;
    return 14;
  }

  static double bottomNavSelectedIconSize(BuildContext context) {
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    if (shortestSide <= 360) return 24;
    if (shortestSide <= 400) return 26;
    return 28;
  }

  static double bottomNavUnselectedIconSize(BuildContext context) {
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    if (shortestSide <= 360) return 20;
    if (shortestSide <= 400) return 22;
    return 24;
  }

  static double buttonFontSize(BuildContext context) {
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    if (shortestSide <= 360) return 14;
    if (shortestSide <= 400) return 16;
    return 18;
  }

  static TextStyle buttonTextStyle(BuildContext context) {
    final base = AppTextTheme.of(context).button;
    return base.copyWith(fontSize: buttonFontSize(context));
  }

  static ButtonStyle primaryButtonStyle(BuildContext context) {
    final theme = Theme.of(context).extension<AppColorTheme>()!;
    final textTheme = AppThemeData.buttonTextStyle(context);
    return TextButton.styleFrom(
      backgroundColor: theme.accentDark,
      foregroundColor: theme.neutralWhite,
      textStyle: textTheme.copyWith(fontWeight: FontWeight.bold),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      minimumSize: const Size(double.infinity, 52),
    );
  }

  static ButtonStyle secondaryButtonStyle(BuildContext context) {
    final theme = Theme.of(context).extension<AppColorTheme>()!;
    final textTheme = AppThemeData.buttonTextStyle(context);
    return TextButton.styleFrom(
      backgroundColor: theme.surface,
      foregroundColor: theme.textPrimary,
      textStyle: textTheme,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      minimumSize: const Size(double.infinity, 52),
    );
  }

  static TextStyle adaptiveTextStyle(BuildContext context, TextStyle base) {
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    final current = base.fontSize ?? 14;
    final double fontSize =
        shortestSide <= 360
            ? current - 2
            : shortestSide <= 400
            ? current
            : current + 2;
    return base.copyWith(fontSize: fontSize);
  }

  /// Dark theme configuration.
  static final darkTheme = ThemeData(
    fontFamily: 'DMSans',
    extensions: [_darkColorTheme, _darkTextTheme],
    brightness: Brightness.dark,
    primaryColor: _darkColorTheme.scaffold,
    scaffoldBackgroundColor: _darkColorTheme.scaffold,
    appBarTheme: AppBarTheme(
      backgroundColor: _darkColorTheme.scaffold,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      iconTheme: IconThemeData(color: _darkColorTheme.textPrimary),
      titleTextStyle: _darkTextTheme.appBarTitle,
      centerTitle: false,
    ),

    dividerTheme: DividerThemeData(
      color: _darkColorTheme.divider.withOpacity(0.56),
      space: 1,
      thickness: 0.4,
    ),

    sliderTheme: SliderThemeData(
      trackHeight: 2,
      activeTrackColor: _darkColorTheme.accent,
      inactiveTrackColor: _darkColorTheme.divider,
      activeTickMarkColor: Colors.transparent,
      inactiveTickMarkColor: Colors.transparent,
      thumbColor: _darkColorTheme.neutralWhite,
      overlayShape: SliderComponentShape.noOverlay,
      tickMarkShape: SliderTickMarkShape.noTickMark,
      showValueIndicator: ShowValueIndicator.never,
      // padding: EdgeInsets.zero,
    ),
    textTheme: TextTheme(
      titleMedium: _darkTextTheme.title,
      titleLarge: _darkTextTheme.largeTitle,
      bodySmall: _darkTextTheme.small,
      titleSmall: _darkTextTheme.small,
    ),
    iconTheme: IconThemeData(color: _darkColorTheme.icon),
    listTileTheme: ListTileThemeData(
      iconColor: _darkColorTheme.icon,
      textColor: _darkColorTheme.textPrimary,
      titleTextStyle: _darkTextTheme.textMedium,
      subtitleTextStyle: _darkTextTheme.textSecondary,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => _darkColorTheme.neutralWhite,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected)
                ? _darkColorTheme.accent
                : _darkColorTheme.divider,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: _darkColorTheme.accentDark,
      foregroundColor: _darkColorTheme.neutralWhite,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: _darkColorTheme.background,
      contentTextStyle: _darkTextTheme.snackBarContent,
      actionTextColor: _darkColorTheme.neutralWhite,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 8,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _lightColorTheme.accentDark,
        foregroundColor: _lightColorTheme.neutralWhite,
        textStyle: _lightTextTheme.button,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        backgroundColor: _darkColorTheme.surface,
        foregroundColor: _darkColorTheme.textPrimary,
        textStyle: _darkTextTheme.button,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: _darkTextTheme.subtitle,
      hintStyle: _darkTextTheme.inputHint,
      floatingLabelStyle: _darkTextTheme.inputLabel,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _darkColorTheme.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _darkColorTheme.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _darkColorTheme.accent, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _darkColorTheme.error),
      ),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: _darkColorTheme.accent,
      selectionColor: _darkColorTheme.accent.withOpacity(0.4),
      selectionHandleColor: _darkColorTheme.accent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: _darkColorTheme.backgroundLight,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      contentTextStyle: _darkTextTheme.small,
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: _darkColorTheme.neutralWhite,
      unselectedLabelColor: _darkColorTheme.inactive,
      labelStyle: _darkTextTheme.tabLabel,
      unselectedLabelStyle: _darkTextTheme.tabUnselectedLabel,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: BoxDecoration(
        color: _darkColorTheme.accent,
        borderRadius: BorderRadius.circular(15),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: _darkColorTheme.scaffold,
      type: BottomNavigationBarType.fixed,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      selectedItemColor: _darkColorTheme.neutralWhite,
      unselectedItemColor: _darkColorTheme.inactive,
      selectedIconTheme: IconThemeData(
        color: _darkColorTheme.neutralWhite,
        size: 28,
      ),
      unselectedIconTheme: IconThemeData(
        color: _darkColorTheme.inactive,
        size: 24,
      ),
      selectedLabelStyle: _darkTextTheme.bottomNavSelectedLabel,
      unselectedLabelStyle: _darkTextTheme.bottomNavUnselectedLabel,
    ),
  );

  /// Light theme configuration.
  static final lightTheme = ThemeData(
    fontFamily: 'DMSans',
    extensions: [_lightColorTheme, _lightTextTheme],
    brightness: Brightness.light,
    primaryColor: _lightColorTheme.neutralWhite,
    scaffoldBackgroundColor: _lightColorTheme.scaffold,
    appBarTheme: AppBarTheme(
      backgroundColor: _lightColorTheme.surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      iconTheme: IconThemeData(color: _lightColorTheme.textPrimary),
      titleTextStyle: _lightTextTheme.appBarTitle,
      centerTitle: false,
    ),
    dividerTheme: DividerThemeData(
      color: _lightColorTheme.divider.withOpacity(0.56),
      space: 1,
      thickness: 0.4,
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 2,
      activeTrackColor: _lightColorTheme.accent,
      inactiveTrackColor: _lightColorTheme.divider,
      activeTickMarkColor: Colors.transparent,
      inactiveTickMarkColor: Colors.transparent,
      thumbColor: _lightColorTheme.neutralWhite,
      overlayShape: SliderComponentShape.noOverlay,
      tickMarkShape: SliderTickMarkShape.noTickMark,
      showValueIndicator: ShowValueIndicator.never,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: _lightColorTheme.accentDark,
      foregroundColor: _lightColorTheme.neutralWhite,
    ),
    iconTheme: IconThemeData(color: _lightColorTheme.icon),
    listTileTheme: ListTileThemeData(
      iconColor: _lightColorTheme.icon,
      textColor: _lightColorTheme.textPrimary,
      titleTextStyle: _lightTextTheme.textMedium,
      subtitleTextStyle: _lightTextTheme.textSecondary,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => _lightColorTheme.neutralWhite,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected)
                ? _lightColorTheme.accent
                : _lightColorTheme.divider,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: _lightTextTheme.subtitle.copyWith(
        color: _lightColorTheme.textPrimary,
      ),
      hintStyle: _lightTextTheme.inputHint.copyWith(
        color: _lightColorTheme.textPrimary.withOpacity(0.5),
      ),
      floatingLabelStyle: _lightTextTheme.inputLabel.copyWith(
        color: _lightColorTheme.textPrimary,
      ),
      filled: true,
      fillColor: _lightColorTheme.scaffold,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _lightColorTheme.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _lightColorTheme.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _lightColorTheme.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _lightColorTheme.error),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: _lightColorTheme.accent,
      selectionColor: _lightColorTheme.accent.withOpacity(0.4),
      selectionHandleColor: _lightColorTheme.accent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: _lightColorTheme.surface,
      elevation: 8,
      actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      titleTextStyle: _lightTextTheme.title.copyWith(
        color: _lightColorTheme.textPrimary,
        fontWeight: FontWeight.bold,
      ),
      contentTextStyle: _lightTextTheme.small.copyWith(
        color: _lightColorTheme.textPrimary,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: _lightColorTheme.background,
      contentTextStyle: _lightTextTheme.snackBarContent,
      actionTextColor: _lightColorTheme.neutralWhite,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 8,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _lightColorTheme.accent,
        foregroundColor: _lightColorTheme.textPrimary,
        textStyle: _lightTextTheme.button,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        backgroundColor: _lightColorTheme.surface,
        foregroundColor: _lightColorTheme.textPrimary,
        textStyle: _lightTextTheme.button.copyWith(fontWeight: FontWeight.bold),
        minimumSize: const Size(80, 52),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: _lightColorTheme.neutralWhite,
      unselectedLabelColor: _lightColorTheme.inactive,
      labelStyle: _lightTextTheme.tabLabel,
      unselectedLabelStyle: _lightTextTheme.tabUnselectedLabel,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: BoxDecoration(
        color: _lightColorTheme.accent,
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: _lightColorTheme.surface,
      type: BottomNavigationBarType.fixed,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      selectedItemColor: _lightColorTheme.accentDark,
      unselectedItemColor: _lightColorTheme.textPrimary.withOpacity(0.4),
      selectedIconTheme: IconThemeData(
        color: _lightColorTheme.accentDark,
        size: 28,
      ),
      unselectedIconTheme: IconThemeData(
        color: _lightColorTheme.textPrimary.withOpacity(0.4),
        size: 24,
      ),
      selectedLabelStyle: _lightTextTheme.bottomNavSelectedLabel,
      unselectedLabelStyle: _lightTextTheme.bottomNavUnselectedLabel,
    ),
  );
}
