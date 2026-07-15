import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/features/calendar/bloc/calendar_bloc.dart';
import 'package:focus/features/statistics/bloc/statistics_bloc.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SummaryWidget extends StatelessWidget {
  const SummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardTextColor = theme.textPrimary;
    final cardColor = isDark ? theme.backgroundLight : theme.scaffold;

    final labelStyle = textTheme.smallSecondary.copyWith(
      fontWeight: FontWeight.w500,
      fontSize: 12,
      color: theme.textPrimary,
    );

    return BlocBuilder<StatisticsBloc, StatisticsState>(
      builder: (context, state) {
        final income = state.stats?.totalIncome ?? 0;
        final clients = state.stats?.totalClients ?? 0;
        final avg = clients > 0 ? income / clients : 0.0;

        final incomeText =
            '${NumberFormat.decimalPattern('ru_RU').format(income.round())} ₽';
        final clientsText = '$clients';
        final avgText =
            '${NumberFormat.decimalPattern('ru_RU').format(avg.round())} ₽';

        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          incomeText,
                          style: textTheme.largeTitle.copyWith(
                            fontSize: 38,
                            color: theme.accent,
                          ),
                        ),
                        Text('Доход за месяц', style: labelStyle),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _StatPill(
                          label: 'Клиентов',
                          value: clientsText,
                          accent: false,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatPill(
                          label: 'Средний чек',
                          value: avgText,
                          accent: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<double?>(
                    future: _loadMonthlyGoal(),
                    builder: (context, snap) {
                      final goal = snap.data ?? 0;
                      if (goal <= 0) return const SizedBox.shrink();
                      final progress = (income / goal).clamp(0.0, 1.0);
                      final percentText =
                          '${(progress * 100).toStringAsFixed(0)}%';
                      final goalText =
                          '${NumberFormat.decimalPattern('ru_RU').format(goal.round())} ₽';
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Моя цель: $goalText', style: labelStyle),
                              Text(percentText, style: labelStyle),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _ProgressBar(progress: progress),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<double?> _loadMonthlyGoal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('monthly_income_goal') ?? 0;
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    this.accent = false,
  });
  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final bgColor = accent ? theme.accent.withOpacity(0.92) : theme.scaffold;
    final onColor =
        accent
            ? (theme.accent.computeLuminance() > 0.5
                ? Colors.black
                : Colors.white)
            : theme.textPrimary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: accent ? null : bgColor,
        gradient:
            accent
                ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    theme.accent.withOpacity(0.95),
                    theme.accent.withOpacity(0.75),
                  ],
                )
                : null,
        borderRadius: BorderRadius.circular(16),
        border: accent ? null : Border.all(color: theme.divider),
        boxShadow: [
          BoxShadow(
            color: (accent ? theme.accent : theme.textPrimary).withOpacity(
              0.12,
            ),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(label, style: textTheme.superSmall.copyWith(color: onColor)),
          const SizedBox(height: 2),
          Text(
            value,
            style: textTheme.textMedium.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: onColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    return Container(
      height: 10,
      decoration: BoxDecoration(
        color: theme.divider.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: progress,
          child: Container(
            decoration: BoxDecoration(
              color: theme.accent,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }
}
