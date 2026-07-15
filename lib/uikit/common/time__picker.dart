import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';
import 'package:intl/intl.dart';

const _kMinuteInterval = 15;

class TimePickerSpinnerWidget extends StatefulWidget {
  const TimePickerSpinnerWidget({
    super.key,
    required this.init,
    required this.theme,
    required this.textTheme,
    required this.controller,
    this.backgroundColor,
  });

  final DateTime init;
  final AppColorTheme theme;
  final AppTextTheme textTheme;
  final TextEditingController controller;
  final Color? backgroundColor;

  @override
  State<TimePickerSpinnerWidget> createState() =>
      _TimePickerSpinnerWidgetState();
}

class _TimePickerSpinnerWidgetState extends State<TimePickerSpinnerWidget> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final textTheme = widget.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () async {
            setState(() => _active = true);
            final initial = DateTime(
              widget.init.year,
              widget.init.month,
              widget.init.day,
              widget.init.hour,
              widget.init.minute - (widget.init.minute % _kMinuteInterval),
            );
            await showModalBottomSheet<void>(
              context: context,
              backgroundColor: theme.scaffold,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              builder: (ctx) {
                return SizedBox(
                  height: 240,
                  child: CupertinoTheme(
                    data: CupertinoThemeData(
                      textTheme: CupertinoTextThemeData(
                        dateTimePickerTextStyle: TextStyle(
                          color: widget.theme.textPrimary,
                          fontSize: 21,
                        ),
                      ),
                    ),
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.time,
                      minuteInterval: _kMinuteInterval,
                      initialDateTime: initial,
                      use24hFormat: true,
                      onDateTimeChanged: (dt) {
                        widget.controller.text = DateFormat('HH:mm').format(dt);
                      },
                    ),
                  ),
                );
              },
            );
            if (mounted) setState(() => _active = false);
          },
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.controller,
            builder: (context, value, __) {
              return TimePickerWidget(
                theme: theme,
                textTheme: textTheme,
                value: value,
                active: _active,
                onChanged: (val) {
                  widget.controller.value = val;
                },
                backgroundColor: widget.backgroundColor,
              );
            },
          ),
        ),
        // SizedBox(height: 6),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: widget.controller,
          builder: (context, value, __) {
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }
}

class TimePickerWidget extends StatelessWidget {
  const TimePickerWidget({
    super.key,
    required this.theme,
    required this.textTheme,
    required this.value,
    required this.active,
    required this.onChanged,
    this.backgroundColor,
  });

  final AppColorTheme theme;
  final AppTextTheme textTheme;
  final TextEditingValue value;
  final bool active;
  final ValueChanged<TextEditingValue> onChanged;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.scaffold,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              active ? theme.textPrimary : theme.textPrimary.withOpacity(0.2),
          width: active ? 1.5 : 1,
        ),
      ),
      child: Text(
        value.text.isEmpty ? 'Выбрать' : value.text,
        style: textTheme.text.copyWith(color: theme.textPrimary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        softWrap: false,
      ),
    );
  }
}
