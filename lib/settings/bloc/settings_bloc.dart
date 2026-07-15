import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:focus/data/models/settings_model.dart';
import 'package:focus/domain/repositories/settings_db.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._settingsDatasource) : super(const SettingsState()) {
    on<SettingsRequested>(_onSettingsRequested);
    on<SettingsUpdated>(_onSettingsUpdated);
  }

  final SettingsLocalDatasource _settingsDatasource;

  Future<void> _onSettingsRequested(
    SettingsRequested event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsStatus.loading, errorMessage: null));
    try {
      final settings = await _settingsDatasource.loadSettings();
      emit(
        state.copyWith(
          status: SettingsStatus.success,
          settings: settings,
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onSettingsUpdated(
    SettingsUpdated event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: SettingsStatus.loading, errorMessage: null));
    try {
      await _settingsDatasource.saveSettings(event.settings);
      emit(
        state.copyWith(
          status: SettingsStatus.success,
          settings: event.settings,
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}

