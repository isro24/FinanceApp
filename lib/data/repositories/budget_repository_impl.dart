import 'package:finance_app/data/datasources/local/budget_local_datasource.dart';
import 'package:finance_app/data/models/budget_model.dart';
import 'package:finance_app/domain/entities/budget_entity.dart';
import 'package:finance_app/domain/repositories/budget_repository.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  final BudgetLocalDataSource localDataSource;

  BudgetRepositoryImpl(this.localDataSource);

  @override
  Future<List<BudgetEntity>> getBudgets(int month, int year) async {
    final models = await localDataSource.getBudgets(month, year);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<BudgetEntity?> getBudgetByCategory(
    int categoryId,
    int month,
    int year,
  ) async {
    final model = await localDataSource.getBudgetByCategory(
      categoryId,
      month,
      year,
    );
    return model?.toEntity();
  }

  @override
  Future<void> setBudget(BudgetEntity budget) {
    return localDataSource.setBudget(budget.toModel());
  }

  @override
  Future<void> deleteBudget(int id) {
    return localDataSource.deleteBudget(id);
  }
}
