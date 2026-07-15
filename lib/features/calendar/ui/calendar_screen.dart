import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/data/models/day_stat_model.dart';
import 'package:focus/features/calendar/bloc/calendar_bloc.dart';
import 'package:focus/features/calendar/ui/widgets/filter_calendar_widget.dart';
import 'package:focus/features/calendar/ui/widgets/top_widgets/summary_widget.dart';
import 'package:focus/router/router.dart';
import 'package:focus/uikit/themes/colors/app_colors.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';
import 'package:focus/features/statistics/bloc/statistics_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:focus/features/day/bloc/day_bloc.dart';
import 'package:focus/features/day/ui/appointment_list_widget.dart';
import 'package:flutter/services.dart';
import 'package:table_calendar/table_calendar.dart';

@RoutePage()
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDay = DateTime.now();
  int _year = DateTime.now().year;
  int _month = DateTime.now().month;
  bool _showIncome = false;
  final ScrollController _daysCtrl = ScrollController();
  static const double _chipWidth = 48;
  static const double _chipHeight = 64;
  static const double _chipSpacing = 8;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    final d = DateTime(_year, _month, 1);
    final s = _selectedDay;
    context.read<CalendarBloc>().add(
      CalendarMonthRequested(
        year: d.year,
        month: d.month,
        selectedDay: s,
        focusedDay: d,
      ),
    );
    context.read<StatisticsBloc>().add(
      StatisticsMonthRequested(year: d.year, month: d.month),
    );
    context.read<DayBloc>().add(DayRequested(_selectedDay));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSelectedDay();
    });
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _showIncome = prefs.getBool('calendar_show_income') ?? false;
    });
  }

  Future<void> _toggleShowIncome(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('calendar_show_income', value);
    setState(() {
      _showIncome = value;
    });
  }

  DayStatModel? _getDayStat(DateTime day, List<DayStatModel> stats) {
    try {
      return stats.firstWhere((d) => isSameDay(d.date, day));
    } catch (_) {
      return null;
    }
  }

  void _showSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColorTheme.of(context).backgroundLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final theme = AppColorTheme.of(context);
            final textTheme = AppTextTheme.of(context);
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Настройки календаря', style: textTheme.title),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Показывать доход',
                        style: textTheme.text.copyWith(),
                      ),
                      Switch(
                        value: _showIncome,
                        onChanged: (val) {
                          _toggleShowIncome(val);
                          setModalState(() {});
                        },
                        activeColor: theme.accent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _onDaySelected(DateTime selectedDay) {
    setState(() {
      _selectedDay = selectedDay;
    });
    context.read<DayBloc>().add(DayRequested(selectedDay));
    _scrollToSelectedDay();
    context.pushRoute(DayRoute(selectedDate: selectedDay));
  }

  bool _isWeekend(DateTime day) {
    return day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.height < 700 || size.width < 360;
    final dowH = isSmall ? 18.0 : 20.0;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: FilterCalendarWidget(
          month: _month,
          year: _year,
          onMonthChanged: (m) {
            setState(() {
              _month = m;
            });
            final d = DateTime(_year, _month, 1);
            context.read<CalendarBloc>().add(
              CalendarMonthRequested(
                year: _year,
                month: _month,
                selectedDay: _selectedDay,
                focusedDay: d,
              ),
            );
            context.read<StatisticsBloc>().add(
              StatisticsMonthRequested(year: _year, month: _month),
            );
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _scrollToSelectedDay();
            });
          },
          onYearChanged: (y) {
            setState(() {
              _year = y;
            });
            final d = DateTime(_year, _month, 1);
            context.read<CalendarBloc>().add(
              CalendarMonthRequested(
                year: _year,
                month: _month,
                selectedDay: _selectedDay,
                focusedDay: d,
              ),
            );
            context.read<StatisticsBloc>().add(
              StatisticsMonthRequested(year: _year, month: _month),
            );
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _scrollToSelectedDay();
            });
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              SummaryWidget(),
              const SizedBox(height: 4),
              BlocBuilder<CalendarBloc, CalendarState>(
                builder: (context, state) {
                  final first = DateTime(_year, _month, 1);
                  final last = DateTime(_year, _month + 1, 0);
                  final daysCount = last.day;
                  final days = List.generate(
                    daysCount,
                    (i) => DateTime(_year, _month, i + 1),
                  );
                  return SizedBox(
                    height: _chipHeight + 28,
                    child: ListView.separated(
                      controller: _daysCtrl,
                      scrollDirection: Axis.horizontal,
                      itemCount: days.length,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      separatorBuilder:
                          (_, __) => const SizedBox(width: _chipSpacing),
                      itemBuilder: (context, i) {
                        final d = days[i];
                        final stat = _getDayStat(d, state.days);
                        const dows = ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'];
                        final dowLabel = dows[(d.weekday + 6) % 7];
                        final isWeekend =
                            d.weekday == DateTime.saturday ||
                            d.weekday == DateTime.sunday;
                        final dowColor =
                            isWeekend
                                ? AppColorTheme.of(
                                  context,
                                ).textInactive.withOpacity(0.8)
                                : AppColorTheme.of(
                                  context,
                                ).textInactive.withOpacity(0.6);
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                dowLabel,
                                style: AppTextTheme.of(context).superSmall
                                    .copyWith(color: dowColor, fontSize: 9),
                              ),
                            ),
                            _DayChip(
                              day: d,
                              isSelected: isSameDay(d, _selectedDay),
                              isToday: isSameDay(d, DateTime.now()),
                              hasAppointments: stat != null,
                              income:
                                  _showIncome && stat != null
                                      ? stat.income.toInt()
                                      : 0,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                _onDaySelected(d);
                              },
                              width: _chipWidth,
                              height: _chipHeight,
                            ),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 4),
              Builder(
                builder:
                    (context) => Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColorTheme.of(
                        context,
                      ).divider.withOpacity(0.18),
                    ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: BlocBuilder<DayBloc, DayState>(
                  builder: (context, state) {
                    if (state.status == DayStatus.loading) {
                      final theme = AppColorTheme.of(context);
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: 4,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          return Container(
                            height: 88,
                            decoration: BoxDecoration(
                              color: theme.backgroundLight.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: theme.divider.withOpacity(0.2),
                              ),
                            ),
                          );
                        },
                      );
                    }
                    if (state.status == DayStatus.failure) {
                      return Center(
                        child: Text(
                          'Ошибка загрузки записей',
                          style: AppTextTheme.of(context).text,
                        ),
                      );
                    }
                    return AppointmentListWidget(
                      selectedDate: _selectedDay,
                      appointments: state.appointments,
                      showAddButton: false,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColorTheme.of(context).accentDark,
        onPressed: () {
          context.pushRoute(AppointmentEditRoute(selectedDate: _selectedDay));
        },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Icon(
          Icons.add,
          size: 26,
          color: AppColorTheme.of(context).neutralWhite,
        ),
      ),
    );
  }

  void _scrollToSelectedDay() {
    if (!_daysCtrl.hasClients) return;
    final daysInMonth = DateTime(_year, _month + 1, 0).day;
    int index =
        _selectedDay.month == _month && _selectedDay.year == _year
            ? (_selectedDay.day - 1).clamp(0, daysInMonth - 1)
            : 0;
    final screenW = MediaQuery.of(context).size.width;
    // Horizontal padding: 16 + list padding 4
    final contentW = screenW - 32 - 8;
    final itemExtent = _chipWidth + _chipSpacing;
    double target = index * itemExtent - (contentW / 2 - _chipWidth / 2);
    if (target < 0) target = 0;
    final maxScroll = (_daysCtrl.position.maxScrollExtent);
    if (target > maxScroll) target = maxScroll;
    _daysCtrl.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.hasAppointments,
    required this.income,
    required this.onTap,
    required this.width,
    required this.height,
  });

  final DateTime day;
  final bool isSelected;
  final bool isToday;
  final bool hasAppointments;
  final int income;
  final VoidCallback onTap;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final txt = AppTextTheme.of(context);
    final isActive = isSelected || isToday;
    final borderColor = isActive ? theme.accentDark : Colors.transparent;
    final bg =
        isActive ? theme.accentDark.withOpacity(0.16) : theme.backgroundLight;
    final textColor = isActive ? theme.neutralWhite : theme.textPrimary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow:
              isActive
                  ? [
                    BoxShadow(
                      color: theme.accentDark.withOpacity(0.16),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ]
                  : [],
        ),
        child: Stack(
          children: [
            Center(
              child: Text(
                '${day.day}',
                style: txt.smallBold.copyWith(color: textColor, fontSize: 14),
              ),
            ),
            if (hasAppointments)
              Positioned(
                bottom: 6,
                right: 6,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: theme.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            if (income > 0)
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '$income',
                    style: txt.superSmall.copyWith(
                      color: theme.textPrimary,
                      fontSize: 8,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
