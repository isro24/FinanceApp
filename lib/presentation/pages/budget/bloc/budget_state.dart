import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/budget_entity.dart';
import 'package:finance_app/domain/entities/category_entity.dart';

sealed class BudgetState extends Equatable {
  const BudgetState();

  @override
  List<Object?> get props => [];
}

final class BudgetInitial extends BudgetState {
  const BudgetInitial();
}

final class BudgetLoading extends BudgetState {
  const BudgetLoading();
}

final class BudgetLoaded extends BudgetState {
  final List<BudgetEntity> budgets;
  final List<CategoryEntity> categories;
  final Map<int, int> expenseByCategory;
  final DateTime selectedMonth;

  const BudgetLoaded({
    required this.budgets,
    required this.categories,
    required this.expenseByCategory,
    required this.selectedMonth,
  });

  @override
  List<Object> get props => [
    budgets,
    categories,
    expenseByCategory,
    selectedMonth,
  ];

  BudgetLoaded copyWith({
    List<BudgetEntity>? budgets,
    List<CategoryEntity>? categories,
    Map<int, int>? expenseByCategory,
    DateTime? selectedMonth,
  }) {
    return BudgetLoaded(
      budgets: budgets ?? this.budgets,
      categories: categories ?? this.categories,
      expenseByCategory: expenseByCategory ?? this.expenseByCategory,
      selectedMonth: selectedMonth ?? this.selectedMonth,
    );
  }
}

final class BudgetActionSuccess extends BudgetState {
  final String message;
  const BudgetActionSuccess(this.message);

  @override
  List<Object> get props => [message];
}

final class BudgetError extends BudgetState {
  final String message;
  const BudgetError(this.message);

  @override
  List<Object> get props => [message];
}
