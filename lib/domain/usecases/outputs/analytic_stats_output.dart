import 'package:equatable/equatable.dart';

class BudgetVsSpending extends Equatable {
  final String categoryName;
  final double budget;
  final double spent;

  const BudgetVsSpending({
    required this.categoryName,
    required this.budget,
    required this.spent,
  });

  double get percentage =>
      budget > 0 ? (spent / budget * 100).clamp(0, 100) : 0;

  bool get isOverBudget => spent > budget;

  @override
  List<Object?> get props => [categoryName, budget, spent];
}

class AnalyticStatsOutput extends Equatable {
  final Map<String, double> expenseByCategory;
  final double totalExpense;
  final List<double> weeklyIncome;
  final List<double> weeklyExpense;
  final List<DateTime> weeklyDates;
  final List<BudgetVsSpending> budgetVsSpendingData;
  final double totalBudget;
  final double totalBudgetSpent;
  final DateTime selectedBudgetMonth;
  final Map<String, double> expenseByWallet;
  final String insightMessage;

  const AnalyticStatsOutput({
    required this.expenseByCategory,
    required this.totalExpense,
    required this.weeklyIncome,
    required this.weeklyExpense,
    required this.weeklyDates,
    required this.budgetVsSpendingData,
    required this.totalBudget,
    required this.totalBudgetSpent,
    required this.selectedBudgetMonth,
    required this.expenseByWallet,
    required this.insightMessage,
  });

  @override
  List<Object?> get props => [
    expenseByCategory,
    totalExpense,
    weeklyIncome,
    weeklyExpense,
    weeklyDates,
    budgetVsSpendingData,
    totalBudget,
    totalBudgetSpent,
    selectedBudgetMonth,
    expenseByWallet,
    insightMessage,
  ];
}
