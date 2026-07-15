part of 'statistics_bloc.dart';

enum StatisticsStatus { initial, loading, success, failure }

class StatisticsState extends Equatable {
  const StatisticsState({
    this.status = StatisticsStatus.initial,
    this.stats,
    this.bestDays = const [],
    this.errorMessage,
  });

  final StatisticsStatus status;
  final MonthlyStatsModel? stats;
  final List<DayStatModel> bestDays;
  final String? errorMessage;

  StatisticsState copyWith({
    StatisticsStatus? status,
    MonthlyStatsModel? stats,
    List<DayStatModel>? bestDays,
    String? errorMessage,
  }) {
    return StatisticsState(
      status: status ?? this.status,
      stats: stats ?? this.stats,
      bestDays: bestDays ?? this.bestDays,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, stats, bestDays, errorMessage];
}
