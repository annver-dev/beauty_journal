import 'package:flutter/material.dart';
import 'package:focus/uikit/common/main_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/features/statistics/bloc/statistics_bloc.dart';
import 'package:intl/intl.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';

class BestDaysWidget extends StatelessWidget {
  const BestDaysWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTextTheme.of(context);
    final theme = AppColorTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final itemColor = isDark ? theme.surface : theme.inactive;

    return MainContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Лучшие дни месяца', style: textTheme.textMedium),
          SizedBox(height: 8),
          BlocBuilder<StatisticsBloc, StatisticsState>(
            builder: (context, state) {
              final days = state.bestDays;
              return ListView.builder(
                shrinkWrap: true,
                itemCount: days.length,
                itemBuilder: (context, index) {
                  final d = days[index];
                  final income = d.income;
                  final clients = d.clientCount;
                  final dateStr = DateFormat('d MMMM').format(d.date);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: itemColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              children: [
                                Text(dateStr, style: textTheme.subtitle),
                                Text(
                                  '$clients клиентов',
                                  style: textTheme.small,
                                ),
                              ],
                            ),
                            Text(
                              '${income.toStringAsFixed(0)} р',
                              style: textTheme.subtitle.copyWith(
                                color: theme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
