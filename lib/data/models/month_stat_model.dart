class MonthlyStatsModel {
  final int year;
  final int month;
  final double totalIncome;
  final int totalClients;
  final int totalHours;
  final Map<String, int> hoursByCategory;
  final Map<String, double> incomeByCategory;
  final String? bestCategory;
  final double bestCategoryIncome;

  MonthlyStatsModel({
    required this.year,
    required this.month,
    required this.totalIncome,
    required this.totalClients,
    required this.totalHours,
    this.hoursByCategory = const {},
    this.incomeByCategory = const {},
    this.bestCategory,
    this.bestCategoryIncome = 0.0,
  });
}
