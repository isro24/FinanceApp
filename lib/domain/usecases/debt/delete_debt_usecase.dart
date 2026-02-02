import 'package:finance_app/domain/repositories/debt_repository.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';

class DeleteDebtUseCase {
  final DebtRepository _debtRepository;
  final TransactionRepository _transactionRepository;

  DeleteDebtUseCase(this._debtRepository, this._transactionRepository);

  Future<void> execute(int id) async {
    await _debtRepository.deleteDebt(id);
    await _transactionRepository.deleteTransactionByDebtId(id);
  }
}
