import 'package:finance_app/domain/entities/budget_entity.dart';
import 'package:finance_app/domain/repositories/budget_repository.dart';

class SetBudgetUseCase {
  final BudgetRepository _repository;

  SetBudgetUseCase(this._repository);

  Future<void> execute(BudgetEntity budget) {
    return _repository.setBudget(budget);
  }
}
