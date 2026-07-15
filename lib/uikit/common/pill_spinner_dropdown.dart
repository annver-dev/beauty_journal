import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';

class PillSpinnerDropdown<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onSelected;
  final Color? textColor;
  final Color? iconColor;
  final Color? backgroundColor;
  final bool isClean;
  final TextStyle? textStyle;
  final bool expand;
  final BoxBorder? border;

  const PillSpinnerDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onSelected,
    this.textColor,
    this.iconColor,
    this.backgroundColor,
    this.isClean = false,
    this.textStyle,
    this.expand = true,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // In dark theme, the default background is light (white with opacity),
    // so we must use dark text/icon color to ensure contrast.
    // In light theme, background is divider (greyish) and text is icon (dark), which is fine.
    final effectiveTextColor =
        textColor ??
        (isDark && backgroundColor == null
            ? theme.background
            : theme.textPrimary);
    final effectiveIconColor =
        iconColor ??
        (isDark && backgroundColor == null
            ? theme.background
            : theme.textPrimary);

    return GestureDetector(
      onTap: () async {
        final idx = items.indexOf(value);
        int selectedIndex = idx >= 0 ? idx : 0;
        await showModalBottomSheet<void>(
          context: context,
          backgroundColor: theme.scaffold,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),

          builder: (context) {
            return SizedBox(
              height: 240,
              child: CupertinoPicker(
                itemExtent: 36,
                scrollController: FixedExtentScrollController(
                  initialItem: selectedIndex,
                ),
                onSelectedItemChanged: (i) {
                  selectedIndex = i;
                  onSelected(items[selectedIndex]);
                },
                children: [
                  for (final it in items)
                    Center(
                      child: Text(
                        labelBuilder(it),
                        style: textTheme.text.copyWith(
                          color: theme.textPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
      child:
          isClean
              ? Text(
                labelBuilder(value),
                style: textTheme.title.copyWith(
                  color: textColor ?? theme.textPrimary,
                ),
              )
              : Container(
                height: MediaQuery.of(context).size.height * 0.043,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.textPrimary.withOpacity(0.2),
                    width: 1,
                  ),
                  color:
                      backgroundColor ??
                      (isDark
                          ? theme.neutralWhite.withOpacity(0.6)
                          : theme.scaffold),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (expand)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            labelBuilder(value),
                            style: (textStyle ?? textTheme.text).copyWith(
                              color: effectiveTextColor,
                            ),
                            maxLines: 1,
                          ),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          labelBuilder(value),
                          style: (textStyle ?? textTheme.text).copyWith(
                            color: effectiveTextColor,
                          ),
                          maxLines: 1,
                        ),
                      ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.expand_more,
                      size: 20,
                      color: effectiveIconColor,
                    ),
                  ],
                ),
              ),
    );
  }
}
