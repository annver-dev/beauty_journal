import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/features/shop/bloc/shop_state.dart';
import 'package:focus/features/statistics/bloc/statistics_bloc.dart';
import 'package:focus/features/shop/bloc/shop_bloc.dart';
import 'package:focus/features/shop/ui/paywall_screen.dart';
import 'package:focus/features/shop/ui/widgets/premium_lock_widget.dart';
import 'package:focus/features/statistics/ui/widgets/grid_info_boxs.dart';
import 'package:focus/router/router.dart';
import 'package:focus/uikit/common/main_container.dart';
import 'package:focus/uikit/common/pill_spinner_dropdown.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';

@RoutePage()
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  @override
  void initState() {
    super.initState();
    final shopState = context.read<ShopBloc>().state;
    if (shopState.isPremium) {
      _loadData();
    }
  }

  void _loadData() {
    final now = DateTime.now();
    final statsBloc = context.read<StatisticsBloc>();
    if (statsBloc.state.status == StatisticsStatus.initial) {
      statsBloc.add(StatisticsMonthRequested(year: now.year, month: now.month));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = AppTextTheme.of(context);
    final theme = AppColorTheme.of(context);

    return BlocListener<ShopBloc, ShopState>(
      listener: (context, state) {
        if (state.isPremium) {
          _loadData();
        }
      },
      child: BlocBuilder<ShopBloc, ShopState>(
        builder: (context, shopState) {
          final isPremium = shopState.isPremium;

          if (shopState.isLoading) {
            return Scaffold(
              backgroundColor: theme.scaffold,
              appBar: AppBar(
                backgroundColor: theme.background,
                elevation: 0,
                title: Text('Статистика', style: textTheme.title),
              ),
              body: const Center(child: CircularProgressIndicator()),
            );
          }

          if (!isPremium) {
            return Scaffold(
              backgroundColor: theme.scaffold,
              appBar: AppBar(
                backgroundColor: theme.background,
                elevation: 0,
                title: Text('Статистика', style: textTheme.title),
              ),
              body: const PremiumLockWidget(
                title: 'Статистика недоступна',
                description:
                    'Подробная статистика доходов и расходов доступна только в Premium версии.',
              ),
            );
          }

          return Scaffold(
            backgroundColor: theme.scaffold,
            appBar: AppBar(
              backgroundColor: theme.background,
              elevation: 0,
              title: Text('Статистика', style: textTheme.title),
            ),
            body: BlocBuilder<StatisticsBloc, StatisticsState>(
              builder: (context, state) {
                if (state.status == StatisticsStatus.failure) {
                  return Center(child: Text('Ошибка: ${state.errorMessage}'));
                }
                if (state.status == StatisticsStatus.loading &&
                    state.stats == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                return SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Builder(
                          builder: (context) {
                            final now = DateTime.now();
                            final currentYear = state.stats?.year ?? now.year;
                            final currentMonth =
                                state.stats?.month ?? now.month;
                            final years = List<int>.generate(
                              71,
                              (i) => 2000 + i,
                            );
                            final months = List<int>.generate(12, (i) => i + 1);
                            return Row(
                              children: [
                                PillSpinnerDropdown<int>(
                                  value: currentMonth,
                                  items: months,
                                  labelBuilder:
                                      (m) => m.toString().padLeft(2, '0'),
                                  onSelected: (m) {
                                    context.read<StatisticsBloc>().add(
                                      StatisticsMonthRequested(
                                        year: currentYear,
                                        month: m,
                                      ),
                                    );
                                  },
                                  expand: false,
                                ),
                                const SizedBox(width: 8),
                                PillSpinnerDropdown<int>(
                                  value: currentYear,
                                  items: years,
                                  labelBuilder:
                                      (y) => y.toString().substring(2),
                                  onSelected: (y) {
                                    context.read<StatisticsBloc>().add(
                                      StatisticsMonthRequested(
                                        year: y,
                                        month: currentMonth,
                                      ),
                                    );
                                  },
                                  expand: false,
                                ),
                                const Spacer(),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        const GridInfoBoxs(),
                        const SizedBox(height: 24),
                        Builder(
                          builder: (context) {
                            final stats =
                                context.read<StatisticsBloc>().state.stats;
                            if (stats == null ||
                                (stats.hoursByCategory.isEmpty &&
                                    stats.incomeByCategory.isEmpty)) {
                              return const SizedBox.shrink();
                            }
                            final textTheme = AppTextTheme.of(context);
                            final theme = AppColorTheme.of(context);

                            List<MapEntry<String, int>> hoursEntries =
                                stats.hoursByCategory.entries.toList()
                                  ..sort((a, b) => b.value.compareTo(a.value));
                            List<MapEntry<String, double>> incomeEntries =
                                stats.incomeByCategory.entries.toList()
                                  ..sort((a, b) => b.value.compareTo(a.value));

                            Widget buildList<T>({
                              required String title,
                              required List<T> entries,
                              required String Function(T) lineBuilder,
                            }) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(title, style: textTheme.title),
                                  const SizedBox(height: 12),
                                  MainContainer(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 8,
                                      ),
                                      child: Column(
                                        children:
                                            entries.isEmpty
                                                ? [
                                                  Text(
                                                    'Нет данных',
                                                    style:
                                                        textTheme.textSecondary,
                                                  ),
                                                ]
                                                : entries
                                                    .take(8)
                                                    .map(
                                                      (e) => ListTile(
                                                        dense: true,
                                                        contentPadding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 8,
                                                              vertical: 0,
                                                            ),
                                                        title: Text(
                                                          lineBuilder(e),
                                                          style: textTheme.text,
                                                        ),
                                                      ),
                                                    )
                                                    .toList(),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildList<MapEntry<String, int>>(
                                  title: 'Затратные по времени категории',
                                  entries: hoursEntries,
                                  lineBuilder: (e) => '${e.key} — ${e.value} ч',
                                ),
                                const SizedBox(height: 16),
                                buildList<MapEntry<String, double>>(
                                  title: 'Доход по категориям',
                                  entries: incomeEntries,
                                  lineBuilder:
                                      (e) =>
                                          '${e.key} — ${e.value.toStringAsFixed(0)} ₽',
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        Text('Инструменты', style: textTheme.title),
                        const SizedBox(height: 12),
                        MainContainer(
                          child: Column(
                            children: [
                              ListTile(
                                leading: Icon(
                                  Icons.folder_special,
                                  color: theme.textPrimary,
                                ),
                                title: Text(
                                  'Мои портфолио',
                                  style: textTheme.text,
                                ),
                                trailing: Icon(
                                  Icons.chevron_right,
                                  color: theme.textPrimary,
                                ),
                                onTap:
                                    () => context.pushRoute(
                                      const PortfolioListRoute(),
                                    ),
                              ),
                              Divider(color: theme.divider),
                              ListTile(
                                leading: Icon(
                                  Icons.list_alt,
                                  color: theme.textPrimary,
                                ),
                                title: Text(
                                  'Мои прайсы',
                                  style: textTheme.text,
                                ),
                                trailing: Icon(
                                  Icons.chevron_right,
                                  color: theme.textPrimary,
                                ),
                                onTap:
                                    () => context.pushRoute(
                                      const PriceListListRoute(),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
