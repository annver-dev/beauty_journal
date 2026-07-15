import 'package:flutter/material.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';

class MainTopWidget extends StatelessWidget {
  const MainTopWidget({super.key, required this.child, this.height = 0.20});
  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colorTheme = AppColorTheme.of(context);
    return Container(
      color: colorTheme.background,
      height: height,
      child: child,
    );
  }
}
