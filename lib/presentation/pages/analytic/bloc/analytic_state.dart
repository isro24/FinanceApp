import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/usecases/outputs/analytic_stats_output.dart';

sealed class AnalyticState extends Equatable {
  const AnalyticState();

  @override
  List<Object?> get props => [];
}

final class AnalyticInitial extends AnalyticState {
  const AnalyticInitial();
}

final class AnalyticLoading extends AnalyticState {
  const AnalyticLoading();
}

final class AnalyticLoaded extends AnalyticState {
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

  const AnalyticLoaded({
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
  List<Object> get props => [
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

  AnalyticLoaded copyWith({
    Map<String, double>? expenseByCategory,
    double? totalExpense,
    List<double>? weeklyIncome,
    List<double>? weeklyExpense,
    List<DateTime>? weeklyDates,
    List<BudgetVsSpending>? budgetVsSpendingData,
    double? totalBudget,
    double? totalBudgetSpent,
    DateTime? selectedBudgetMonth,
    Map<String, double>? expenseByWallet,
    String? insightMessage,
  }) {
    return AnalyticLoaded(
      expenseByCategory: expenseByCategory ?? this.expenseByCategory,
      totalExpense: totalExpense ?? this.totalExpense,
      weeklyIncome: weeklyIncome ?? this.weeklyIncome,
      weeklyExpense: weeklyExpense ?? this.weeklyExpense,
      weeklyDates: weeklyDates ?? this.weeklyDates,
      budgetVsSpendingData: budgetVsSpendingData ?? this.budgetVsSpendingData,
      totalBudget: totalBudget ?? this.totalBudget,
      totalBudgetSpent: totalBudgetSpent ?? this.totalBudgetSpent,
      selectedBudgetMonth: selectedBudgetMonth ?? this.selectedBudgetMonth,
      expenseByWallet: expenseByWallet ?? this.expenseByWallet,
      insightMessage: insightMessage ?? this.insightMessage,
    );
  }
}

final class AnalyticError extends AnalyticState {
  final String message;
  const AnalyticError(this.message);

  @override
  List<Object> get props => [message];
}
