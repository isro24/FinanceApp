import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/budget_entity.dart';
import 'package:finance_app/domain/entities/category_entity.dart';

class BudgetListOutput extends Equatable {
  final List<BudgetEntity> budgets;
  final List<CategoryEntity> categories;
  final Map<int, double> expenseByCategory;
  final DateTime selectedMonth;

  const BudgetListOutput({
    required this.budgets,
    required this.categories,
    required this.expenseByCategory,
    required this.selectedMonth,
  });

  @override
  List<Object?> get props => [
    budgets,
    categories,
    expenseByCategory,
    selectedMonth,
  ];
}
