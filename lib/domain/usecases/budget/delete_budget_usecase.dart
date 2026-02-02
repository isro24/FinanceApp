import 'package:finance_app/domain/repositories/budget_repository.dart';

class DeleteBudgetUseCase {
  final BudgetRepository _repository;

  DeleteBudgetUseCase(this._repository);

  Future<void> execute(int id) {
    return _repository.deleteBudget(id);
  }
}
