import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';
import 'package:finance_app/domain/usecases/transaction/update_wallet_balance_usecase.dart';

class SaveTransactionUseCase {
  final TransactionRepository _repository;
  final UpdateWalletBalanceUseCase _updateWalletBalanceUseCase;

  SaveTransactionUseCase(this._repository, this._updateWalletBalanceUseCase);

  Future<void> execute(TransactionEntity transaction) async {
    if (transaction.id > 0) {
      final oldTx = await _repository.getTransactionById(transaction.id);
      await _updateWalletBalanceUseCase.execute(oldTx, isAddition: false);
      await _repository.updateTransaction(transaction);
      await _updateWalletBalanceUseCase.execute(transaction, isAddition: true);
    } else {
      await _repository.addTransaction(transaction);
      await _updateWalletBalanceUseCase.execute(transaction, isAddition: true);
    }
  }
}
