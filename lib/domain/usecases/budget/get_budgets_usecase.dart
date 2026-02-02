import 'package:finance_app/domain/entities/budget_entity.dart';
import 'package:finance_app/domain/repositories/budget_repository.dart';

class GetBudgetsUseCase {
  final BudgetRepository _repository;

  GetBudgetsUseCase(this._repository);

  Future<List<BudgetEntity>> execute(int month, int year) {
    return _repository.getBudgets(month, year);
  }
}
