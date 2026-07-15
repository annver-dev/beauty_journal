import 'package:flutter/material.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';

class PillDropdown<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onSelected;

  const PillDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    return PopupMenuButton<T>(
      onSelected: onSelected,
      itemBuilder:
          (context) =>
              items
                  .map(
                    (it) => PopupMenuItem<T>(
                      value: it,
                      child: Container(
                        decoration: BoxDecoration(
                          color:
                              it == value
                                  ? theme.divider.withOpacity(0.85)
                                  : null,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        child: Text(
                          labelBuilder(it),
                          style:
                              (it == value
                                  ? textTheme.subtitle.copyWith(
                                    color:
                                        AppColorTheme.of(context).textPrimary,
                                  )
                                  : textTheme.subtitle.copyWith(
                                    color:
                                        AppColorTheme.of(context).textPrimary,
                                  )),
                        ),
                      ),
                    ),
                  )
                  .toList(),
      offset: const Offset(0, 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: theme.inactive,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: theme.divider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(labelBuilder(value), style: textTheme.small),
            const Icon(Icons.expand_more, size: 20),
          ],
        ),
      ),
    );
  }
}
