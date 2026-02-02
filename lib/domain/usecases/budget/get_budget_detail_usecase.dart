import 'package:finance_app/domain/entities/budget_entity.dart';
import 'package:finance_app/domain/repositories/budget_repository.dart';

class GetBudgetDetailUseCase {
  final BudgetRepository _repository;

  GetBudgetDetailUseCase(this._repository);

  Future<BudgetEntity?> execute(int categoryId, int month, int year) {
    return _repository.getBudgetByCategory(categoryId, month, year);
  }
}
