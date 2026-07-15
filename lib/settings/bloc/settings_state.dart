part of 'settings_bloc.dart';

enum SettingsStatus { initial, loading, success, failure }

class SettingsState extends Equatable {
  const SettingsState({
    this.status = SettingsStatus.initial,
    this.settings,
    this.errorMessage,
  });

  final SettingsStatus status;
  final SettingsModel? settings;
  final String? errorMessage;

  SettingsState copyWith({
    SettingsStatus? status,
    SettingsModel? settings,
    String? errorMessage,
  }) {
    return SettingsState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        settings,
        errorMessage,
      ];
}

