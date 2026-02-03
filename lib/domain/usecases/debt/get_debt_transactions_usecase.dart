import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';

class GetDebtTransactionsUseCase {
  final TransactionRepository _repository;

  GetDebtTransactionsUseCase(this._repository);

  Future<List<TransactionEntity>> execute(int debtId) async {
    return _repository.getTransactionsListByDebtId(debtId);
  }
}
