import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:focus/data/models/appointment_model.dart';
import 'package:focus/domain/repositories/appointment_repository.dart';

part 'day_event.dart';
part 'day_state.dart';

class DayBloc extends Bloc<DayEvent, DayState> {
  DayBloc(this._appointmentRepository) : super(const DayState()) {
    on<DayRequested>(_onDayRequested);
    on<AppointmentAdded>(_onAppointmentAdded);
    on<AppointmentUpdated>(_onAppointmentUpdated);
    on<AppointmentDeleted>(_onAppointmentDeleted);
  }

  final AppointmentRepository _appointmentRepository;

  Future<void> _onDayRequested(
    DayRequested event,
    Emitter<DayState> emit,
  ) async {
    emit(state.copyWith(status: DayStatus.loading, selectedDate: event.date));
    await emit.forEach(
      _appointmentRepository.getAppointments(event.date),
      onData:
          (appointments) => state.copyWith(
            status: DayStatus.success,
            appointments: appointments,
            selectedDate: event.date,
          ),
      onError:
          (error, stackTrace) => state.copyWith(
            status: DayStatus.failure,
            errorMessage: error.toString(),
          ),
    );
  }

  Future<void> _onAppointmentAdded(
    AppointmentAdded event,
    Emitter<DayState> emit,
  ) async {
    try {
      await _appointmentRepository.createAppointment(
        date: event.date,
        time: event.time,
        clientId: event.clientId,
        clientName: event.clientName,
        clientPhone: event.clientPhone,
        category: event.category,
        price: event.price,
        note: event.note,
        photos: event.photos,
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: DayStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onAppointmentUpdated(
    AppointmentUpdated event,
    Emitter<DayState> emit,
  ) async {
    try {
      await _appointmentRepository.updateAppointment(
        id: event.id,
        date: event.date,
        time: event.time,
        clientId: event.clientId,
        clientName: event.clientName,
        clientPhone: event.clientPhone,
        category: event.category,
        price: event.price,
        note: event.note,
        photos: event.photos,
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: DayStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onAppointmentDeleted(
    AppointmentDeleted event,
    Emitter<DayState> emit,
  ) async {
    try {
      await _appointmentRepository.deleteAppointment(event.id);
    } catch (error) {
      emit(
        state.copyWith(
          status: DayStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
