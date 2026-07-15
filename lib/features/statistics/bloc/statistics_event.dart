part of 'statistics_bloc.dart';

abstract class StatisticsEvent extends Equatable {
  const StatisticsEvent();

  @override
  List<Object> get props => [];
}

class StatisticsMonthRequested extends StatisticsEvent {
  const StatisticsMonthRequested({required this.year, required this.month});

  final int year;
  final int month;

  @override
  List<Object> get props => [year, month];
}
