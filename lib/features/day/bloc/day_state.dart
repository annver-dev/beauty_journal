part of 'day_bloc.dart';

enum DayStatus { initial, loading, success, failure }

class DayState extends Equatable {
  const DayState({
    this.status = DayStatus.initial,
    this.appointments = const [],
    this.selectedDate,
    this.errorMessage,
  });

  final DayStatus status;
  final List<AppointmentModel> appointments;
  final DateTime? selectedDate;
  final String? errorMessage;

  DayState copyWith({
    DayStatus? status,
    List<AppointmentModel>? appointments,
    DateTime? selectedDate,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DayState(
      status: status ?? this.status,
      appointments: appointments ?? this.appointments,
      selectedDate: selectedDate ?? this.selectedDate,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, appointments, selectedDate, errorMessage];
}
