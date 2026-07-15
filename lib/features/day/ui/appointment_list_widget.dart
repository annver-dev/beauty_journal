import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/data/models/appointment_model.dart';
import 'package:focus/features/day/bloc/day_bloc.dart';
import 'package:auto_route/auto_route.dart';
import 'package:focus/router/router.dart';
import 'package:focus/features/day/ui/appointment_dialog.dart';
import 'package:focus/uikit/common/dashed_add_button.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:focus/features/statistics/bloc/statistics_bloc.dart';

class AppointmentListWidget extends StatelessWidget {
  final DateTime selectedDate;
  final List<AppointmentModel> appointments;
  final bool showAddButton;

  const AppointmentListWidget({
    super.key,
    required this.selectedDate,
    required this.appointments,
    this.showAddButton = true,
  });

  void _showAppointmentDialog(
    BuildContext context, [
    AppointmentModel? appointment,
  ]) {
    context.pushRoute(
      AppointmentEditRoute(
        selectedDate: selectedDate,
        existingAppointment: appointment,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    return Column(
      children: [
        if (showAddButton)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DashedAddButton(
              label: 'Добавить запись',
              onTap: () => _showAppointmentDialog(context),
            ),
          ),
        if (appointments.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Text('Нет записей на этот день', style: textTheme.text),
          )
        else
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: appointments.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final appointment = appointments[index];
                final timeText = DateFormat('HH:mm').format(appointment.time);
                final isLast = index == appointments.length - 1;
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 64,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _TimeBadge(timeText: timeText, isLast: isLast),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _AppointmentCard(
                          appointment: appointment,
                          onTap:
                              () =>
                                  _showAppointmentDialog(context, appointment),
                          onDelete: () {
                            showDialog(
                              context: context,
                              builder: (context) {
                                final theme = AppColorTheme.of(context);
                                final textTheme = AppTextTheme.of(context);
                                return Dialog(
                                  backgroundColor: theme.surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Удалить запись?',
                                          style: textTheme.title.copyWith(
                                            color: theme.textPrimary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          'Вы действительно хотите удалить эту запись?',
                                          style: textTheme.text.copyWith(
                                            color: theme.textPrimary
                                                .withOpacity(0.8),
                                          ),
                                        ),
                                        const SizedBox(height: 24),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: TextButton(
                                                onPressed:
                                                    () =>
                                                        Navigator.pop(context),
                                                child: const Text(
                                                  'Отмена',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  softWrap: false,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: TextButton(
                                                style: TextButton.styleFrom(
                                                  backgroundColor: theme.accent,
                                                  foregroundColor:
                                                      theme.neutralWhite,
                                                ),
                                                onPressed: () {
                                                  context.read<DayBloc>().add(
                                                    AppointmentDeleted(
                                                      appointment.id,
                                                    ),
                                                  );
                                                  final d = selectedDate;
                                                  context
                                                      .read<StatisticsBloc>()
                                                      .add(
                                                        StatisticsMonthRequested(
                                                          year: d.year,
                                                          month: d.month,
                                                        ),
                                                      );
                                                  Navigator.pop(context);
                                                },
                                                child: const Text(
                                                  'Удалить',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  softWrap: false,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          showTimeInCard: false,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _TimeBadge extends StatelessWidget {
  final String timeText;
  final bool isLast;
  const _TimeBadge({required this.timeText, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: theme.accent,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          timeText,
          style: textTheme.smallBold.copyWith(
            color: theme.textPrimary,
            fontSize: 15,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 36,
          height: 2,
          decoration: BoxDecoration(
            color: theme.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        if (!isLast) ...[
          const SizedBox(height: 6),
          Expanded(
            child: Align(
              alignment: Alignment.topLeft,
              child: Container(
                width: 2,
                decoration: BoxDecoration(
                  color: theme.accent.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _AppointmentCard extends StatefulWidget {
  final AppointmentModel appointment;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final bool showTimeInCard;

  const _AppointmentCard({
    required this.appointment,
    required this.onTap,
    required this.onDelete,
    this.showTimeInCard = true,
  });

  @override
  State<_AppointmentCard> createState() => _AppointmentCardState();
}

class _AppointmentCardState extends State<_AppointmentCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final timeFormat = DateFormat('HH:mm');

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.divider.withOpacity(0.4), width: 1),
          boxShadow: [
            BoxShadow(
              color: theme.accent.withOpacity(0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                widget.onTap();
              },
              onHighlightChanged: (v) => setState(() => _pressed = v),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.appointment.clientName,
                            style: textTheme.subtitle.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: theme.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (widget.appointment.price != null) ...[
                          const SizedBox(width: 8),
                          _PriceBadge(
                            text:
                                '${widget.appointment.price!.toStringAsFixed(0)} ₽',
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 1,
                      decoration: BoxDecoration(
                        color: theme.divider.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                    if (widget.appointment.category != null ||
                        (widget.appointment.note?.isNotEmpty ?? false))
                      const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (widget.appointment.category != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme.secondary.withOpacity(0.25),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    widget.appointment.category!,
                                    style: textTheme.extraSmall.copyWith(
                                      color: theme.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              if (widget.appointment.note?.isNotEmpty ??
                                  false) ...[
                                const SizedBox(height: 8),
                                Text(
                                  widget.appointment.note!,
                                  style: textTheme.text.copyWith(
                                    color: theme.textPrimary.withOpacity(0.7),
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: theme.error.withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.delete_outline,
                              color: theme.error,
                              size: 20,
                            ),
                            splashRadius: 18,
                            onPressed: widget.onDelete,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PriceBadge extends StatelessWidget {
  final String text;
  const _PriceBadge({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: textTheme.smallBold.copyWith(color: theme.textPrimary),
      ),
    );
  }
}
