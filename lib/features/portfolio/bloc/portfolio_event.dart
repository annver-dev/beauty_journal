part of 'portfolio_bloc.dart';

abstract class PortfolioEvent {
  const PortfolioEvent();
}

class PortfoliosRequested extends PortfolioEvent {
  const PortfoliosRequested();
}

class PortfolioCreated extends PortfolioEvent {
  final String title;
  final List<int> photoIds;

  const PortfolioCreated({required this.title, required this.photoIds});
}

class PortfolioUpdated extends PortfolioEvent {
  final int id;
  final String title;
  final List<int> photoIds;

  const PortfolioUpdated({
    required this.id,
    required this.title,
    required this.photoIds,
  });
}

class PortfolioDeleted extends PortfolioEvent {
  final int id;

  const PortfolioDeleted(this.id);
}
