import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/features/day/bloc/day_bloc.dart';
import 'package:focus/features/day/ui/appointment_list_widget.dart';
import 'package:focus/features/shop/bloc/shop_bloc.dart';
import 'package:focus/features/shop/bloc/shop_event.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';
import 'package:intl/intl.dart';

@RoutePage()
class DayScreen extends StatefulWidget {
  final DateTime selectedDate;

  const DayScreen({super.key, required this.selectedDate});

  @override
  State<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends State<DayScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ShopBloc>().add(const CheckSubscriptionStatus());
    context.read<DayBloc>().add(DayRequested(widget.selectedDate));
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final style = AppTextTheme.of(context).title;
    final dateString = DateFormat('dd.MM.yyyy').format(widget.selectedDate);

    return Scaffold(
      backgroundColor: theme.scaffold,
      appBar: AppBar(
        backgroundColor: theme.background,
        elevation: 0,
        title: Text(dateString, style: style),
      ),
      body: BlocBuilder<DayBloc, DayState>(
        builder: (context, state) {
          if (state.status == DayStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == DayStatus.failure) {
            return Center(
              child: Text(
                'Ошибка загрузки данных',
                style: style.copyWith(color: theme.error),
              ),
            );
          }

          return AppointmentListWidget(
            selectedDate: widget.selectedDate,
            appointments: state.appointments,
          );
        },
      ),
    );
  }
}
