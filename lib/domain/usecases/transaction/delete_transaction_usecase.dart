import 'package:finance_app/domain/repositories/transaction_repository.dart';
import 'package:finance_app/domain/usecases/transaction/update_wallet_balance_usecase.dart';

class DeleteTransactionUseCase {
  final TransactionRepository _repository;
  final UpdateWalletBalanceUseCase _updateWalletBalanceUseCase;

  DeleteTransactionUseCase(this._repository, this._updateWalletBalanceUseCase);

  Future<void> execute(int id) async {
    final tx = await _repository.getTransactionById(id);
    await _updateWalletBalanceUseCase.execute(tx, isAddition: false);
    await _repository.deleteTransaction(id);
  }
}
