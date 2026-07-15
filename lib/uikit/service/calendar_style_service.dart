import 'package:flutter/material.dart';
import 'package:focus/data/models/work_day_model.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';

class DayCellStyle {
  final Color bgColor;
  final Color borderColor;
  final double borderWidth;
  final Color textColor;
  const DayCellStyle({
    required this.bgColor,
    required this.borderColor,
    required this.borderWidth,
    required this.textColor,
  });
}

class CalendarStyleService {
  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool _isWeekend(DateTime day) {
    return day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;
  }

  static bool _isWorking(DateTime day, List<WorkDayModel> workDays) {
    return workDays.any((d) => _isSameDay(d.date, day));
  }

  static DayCellStyle computeDayStyle(
    DateTime day,
    List<WorkDayModel> workDays,
    AppColorTheme theme,
  ) {
    final isWorking = _isWorking(day, workDays);
    final isWeekend = _isWeekend(day);
    final isToday = _isSameDay(day, DateTime.now());
    final bgColor = isWorking ? theme.background : theme.inactive;
    final textColor =
        isWorking
            ? theme.neutralWhite
            : (isWeekend ? theme.error : theme.background);
    final borderColor = isToday ? theme.textPrimary : theme.background;
    final borderWidth = isToday ? 3.0 : 0.0;
    return DayCellStyle(
      bgColor: bgColor,
      borderColor: borderColor,
      borderWidth: borderWidth,
      textColor: textColor,
    );
  }

  static DayCellStyle computeOutsideDayStyle(
    DateTime day,
    AppColorTheme theme,
  ) {
    return DayCellStyle(
      bgColor: theme.inactive,
      borderColor: theme.inactiveVariant,
      borderWidth: 1.5,
      textColor: theme.textPrimary,
    );
  }
}
