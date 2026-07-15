part of 'calendar_bloc.dart';

abstract class CalendarEvent extends Equatable {
  const CalendarEvent();

  @override
  List<Object?> get props => [];
}

class CalendarMonthRequested extends CalendarEvent {
  const CalendarMonthRequested({
    required this.year,
    required this.month,
    this.selectedDay,
    this.focusedDay,
  });

  final int year;
  final int month;
  final DateTime? selectedDay;
  final DateTime? focusedDay;

  @override
  List<Object?> get props => [year, month, selectedDay, focusedDay];
}
