import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:focus/data/models/day_stat_model.dart';
import 'package:focus/data/models/month_stat_model.dart';
import 'package:focus/domain/repositories/appointment_repository.dart';

part 'statistics_event.dart';
part 'statistics_state.dart';

class StatisticsBloc extends Bloc<StatisticsEvent, StatisticsState> {
  StatisticsBloc(this._appointmentRepository) : super(const StatisticsState()) {
    on<StatisticsMonthRequested>(_onMonthRequested);
  }

  final AppointmentRepository _appointmentRepository;

  Future<void> _onMonthRequested(
    StatisticsMonthRequested event,
    Emitter<StatisticsState> emit,
  ) async {
    emit(state.copyWith(status: StatisticsStatus.loading, errorMessage: null));
    try {
      final stats = await _appointmentRepository.getMonthlyStats(
        event.year,
        event.month,
      );
      final bestDays = await _appointmentRepository.getBestDays(
        event.year,
        event.month,
      );

      emit(
        state.copyWith(
          status: StatisticsStatus.success,
          stats: stats,
          bestDays: bestDays,
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        state.copyWith(
          status: StatisticsStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
