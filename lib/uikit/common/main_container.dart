import 'package:flutter/material.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';

class MainContainer extends StatelessWidget {
  const MainContainer({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.backgroundLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.divider),
        boxShadow: [
          BoxShadow(
            color: theme.accent.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
