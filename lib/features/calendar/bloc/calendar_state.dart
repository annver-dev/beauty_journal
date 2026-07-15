part of 'calendar_bloc.dart';

enum CalendarStatus { initial, loading, success, failure }

class CalendarState extends Equatable {
  const CalendarState({
    this.status = CalendarStatus.initial,
    this.days = const [],
    this.selectedDay,
    this.focusedDay,
    this.errorMessage,
  });

  final CalendarStatus status;
  final List<DayStatModel> days;
  final DateTime? selectedDay;
  final DateTime? focusedDay;
  final String? errorMessage;

  CalendarState copyWith({
    CalendarStatus? status,
    List<DayStatModel>? days,
    DateTime? selectedDay,
    DateTime? focusedDay,
    String? errorMessage,
  }) {
    return CalendarState(
      status: status ?? this.status,
      days: days ?? this.days,
      selectedDay: selectedDay ?? this.selectedDay,
      focusedDay: focusedDay ?? this.focusedDay,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    days,
    selectedDay,
    focusedDay,
    errorMessage,
  ];
}
