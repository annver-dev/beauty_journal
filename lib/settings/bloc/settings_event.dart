part of 'settings_bloc.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class SettingsRequested extends SettingsEvent {
  const SettingsRequested();
}

class SettingsUpdated extends SettingsEvent {
  const SettingsUpdated(this.settings);

  final SettingsModel settings;

  @override
  List<Object?> get props => [settings];
}

