import 'package:finance_app/domain/entities/budget_entity.dart';

abstract class BudgetRepository {
  Future<List<BudgetEntity>> getBudgets(int month, int year);
  Future<BudgetEntity?> getBudgetByCategory(int categoryId, int month, int year);
  Future<void> setBudget(BudgetEntity budget);
  Future<void> deleteBudget(int id);
}
