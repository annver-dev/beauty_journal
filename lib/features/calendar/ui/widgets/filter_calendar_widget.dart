import 'package:flutter/material.dart';
import 'package:focus/uikit/common/pill_spinner_dropdown.dart';
import 'package:focus/assets/strings/app_strings.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';

class FilterCalendarWidget extends StatelessWidget {
  const FilterCalendarWidget({
    super.key,
    required this.month,
    required this.year,
    required this.onMonthChanged,
    required this.onYearChanged,
  });

  final int month;
  final int year;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<int> onYearChanged;

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {
              if (month == 1) {
                onMonthChanged(12);
                onYearChanged(year - 1);
              } else {
                onMonthChanged(month - 1);
              }
            },
            icon: Icon(Icons.chevron_left, color: theme.textPrimary, size: 28),
          ),
          Row(
            children: [
              PillSpinnerDropdown<int>(
                value: month,
                items: List.generate(12, (i) => i + 1),
                labelBuilder: (m) => _monthName(m),
                onSelected: (m) => onMonthChanged(m),
                isClean: true,
                textColor: theme.textPrimary,
              ),
              const SizedBox(width: 8),
              PillSpinnerDropdown<int>(
                value: year,
                items: List.generate(100, (i) => 2000 + i),
                labelBuilder: (y) => y.toString(),
                onSelected: (y) => onYearChanged(y),
                isClean: true,
                textColor: theme.textPrimary,
              ),
            ],
          ),
          IconButton(
            onPressed: () {
              if (month == 12) {
                onMonthChanged(1);
                onYearChanged(year + 1);
              } else {
                onMonthChanged(month + 1);
              }
            },
            icon: Icon(
              Icons.chevron_right,
              color: theme.textPrimary,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  String _monthName(int m) {
    // Делаем первую букву заглавной
    final name = AppStrings.monthsNominative[m - 1];
    return name[0].toUpperCase() + name.substring(1);
  }
}
