import 'package:finance_app/core/enums/category_type.dart';
import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/domain/repositories/budget_repository.dart';
import 'package:finance_app/domain/repositories/category_repository.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';
import 'package:finance_app/domain/usecases/outputs/budget_list_output.dart';

class GetBudgetListDataUseCase {
  final BudgetRepository _repository;
  final TransactionRepository _transactionRepository;
  final CategoryRepository _categoryRepository;

  GetBudgetListDataUseCase(
    this._repository,
    this._transactionRepository,
    this._categoryRepository,
  );

  Future<BudgetListOutput> execute(DateTime date) async {
    final month = date.month;
    final year = date.year;

    final budgetsData = await _repository.getBudgets(month, year);
    final allCats = await _categoryRepository.getCategories();
    final systemCatIds = allCats
        .where((c) => c.isSystem)
        .map((c) => c.id)
        .toSet();

    final budgets = budgetsData
        .where((b) => !systemCatIds.contains(b.categoryId))
        .toList();

    final categories = await _categoryRepository.getCategories();
    final expenseCategories = categories
        .where((c) => c.type == CategoryType.expense)
        .toList();
    final allCategories = expenseCategories.where((c) => !c.isSystem).toList();

    final budgetedCategoryIds = budgets.map((b) => b.categoryId).toSet();
    final transactions = await _transactionRepository.getTransactions();
    final expenseMap = <int, double>{};

    for (final t in transactions) {
      if (t.type == TransactionType.expense &&
          t.date.year == year &&
          t.date.month == month &&
          budgetedCategoryIds.contains(t.categoryId) &&
          !systemCatIds.contains(t.categoryId)) {
        expenseMap.update(
          t.categoryId,
          (val) => val + t.amount,
          ifAbsent: () => t.amount.toDouble(),
        );
      }
    }

    return BudgetListOutput(
      budgets: budgets,
      categories: allCategories,
      expenseByCategory: expenseMap,
      selectedMonth: date,
    );
  }
}
