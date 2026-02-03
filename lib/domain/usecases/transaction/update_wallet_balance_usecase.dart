import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/repositories/wallet_repository.dart';

class UpdateWalletBalanceUseCase {
  final WalletRepository _walletRepository;

  UpdateWalletBalanceUseCase(this._walletRepository);

  Future<void> execute(TransactionEntity tx, {required bool isAddition}) async {
    if (tx.debtId != null) return;

    final wallet = await _walletRepository.getWalletById(tx.walletId);
    if (wallet == null) return;

    final amountChange = tx.type == TransactionType.income
        ? tx.amount
        : -tx.amount;
    final finalChange = isAddition ? amountChange : -amountChange;

    final updatedWallet = wallet.copyWith(
      balance: wallet.balance + finalChange,
    );
    await _walletRepository.updateWallet(updatedWallet);
  }
}
