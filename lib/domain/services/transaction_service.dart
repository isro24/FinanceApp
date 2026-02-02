import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/repositories/wallet_repository.dart';

class TransactionService {
  final WalletRepository _walletRepository;

  TransactionService(this._walletRepository);

  Future<void> updateWalletBalance(
    TransactionEntity tx, {
    required bool isAddition,
  }) async {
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
