import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';
import 'package:finance_app/domain/usecases/transaction/update_wallet_balance_usecase.dart';

class AddTransferUseCase {
  final TransactionRepository _repository;
  final UpdateWalletBalanceUseCase _updateWalletBalanceUseCase;

  AddTransferUseCase(this._repository, this._updateWalletBalanceUseCase);

  Future<void> execute({
    required int amount,
    required DateTime date,
    String? note,
    required int sourceWalletId,
    required int targetWalletId,
    String? sourceWalletName,
    String? targetWalletName,
  }) async {
    final sName = sourceWalletName ?? 'Dompet Sumber';
    final tName = targetWalletName ?? 'Dompet Tujuan';

    final expenseTx = TransactionEntity(
      id: 0,
      amount: amount,
      type: TransactionType.expense,
      categoryId: 0,
      walletId: sourceWalletId,
      date: date,
      note: note ?? 'Transfer ke $tName',
    );

    final incomeTx = TransactionEntity(
      id: 0,
      amount: amount,
      type: TransactionType.income,
      categoryId: 0,
      walletId: targetWalletId,
      date: date,
      note: note ?? 'Transfer dari $sName',
    );

    await _addTransaction(expenseTx);
    await _addTransaction(incomeTx);
  }

  Future<void> _addTransaction(TransactionEntity transaction) async {
    await _repository.addTransaction(transaction);
    await _updateWalletBalanceUseCase.execute(transaction, isAddition: true);
  }
}
