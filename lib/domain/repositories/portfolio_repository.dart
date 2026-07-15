import 'package:focus/data/models/portfolio_model.dart';

abstract class PortfolioRepository {
  Stream<List<PortfolioModel>> getPortfolios();
  Future<void> createPortfolio(String title, List<int> photoIds);
  Future<void> updatePortfolio(int id, String title, List<int> photoIds);
  Future<void> deletePortfolio(int id);
}
