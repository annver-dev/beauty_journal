import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:focus/data/models/day_stat_model.dart';
import 'package:focus/domain/repositories/appointment_repository.dart';

part 'calendar_event.dart';
part 'calendar_state.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  CalendarBloc(this._appointmentRepository) : super(const CalendarState()) {
    on<CalendarMonthRequested>(_onMonthRequested);
  }

  final AppointmentRepository _appointmentRepository;

  Future<void> _onMonthRequested(
    CalendarMonthRequested event,
    Emitter<CalendarState> emit,
  ) async {
    emit(state.copyWith(status: CalendarStatus.loading, errorMessage: null));
    try {
      final days = await _appointmentRepository.getDailyStats(
        event.year,
        event.month,
      );
      emit(
        state.copyWith(
          status: CalendarStatus.success,
          days: days,
          focusedDay: event.focusedDay ?? state.focusedDay,
          selectedDay: event.selectedDay ?? state.selectedDay,
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        state.copyWith(
          status: CalendarStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
