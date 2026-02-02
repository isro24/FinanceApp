import 'package:finance_app/domain/usecases/outputs/transaction_form_output.dart';
import 'package:finance_app/domain/repositories/category_repository.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';
import 'package:finance_app/domain/repositories/wallet_repository.dart';

class GetTransactionFormDataUseCase {
  final TransactionRepository _repository;
  final CategoryRepository _categoryRepository;
  final WalletRepository _walletRepository;

  GetTransactionFormDataUseCase({
    required TransactionRepository repository,
    required CategoryRepository categoryRepository,
    required WalletRepository walletRepository,
  }) : _repository = repository,
       _categoryRepository = categoryRepository,
       _walletRepository = walletRepository;

  Future<TransactionFormOutput> execute({int? transactionId}) async {
    final allCategories = await _categoryRepository.getCategories();
    final categories = allCategories.where((c) => !c.isSystem).toList();
    final wallets = await _walletRepository.getWallets();

    if (transactionId != null && transactionId > 0) {
      final transaction = await _repository.getTransactionById(transactionId);

      int? counterpartWalletId;

      if (transaction.categoryId == 0) {
        final allTransactions = await _repository.getTransactions();
        final counterpart = allTransactions
            .where(
              (t) =>
                  t.id != transaction.id &&
                  t.categoryId == 0 &&
                  t.amount == transaction.amount &&
                  t.date.isAtSameMomentAs(transaction.date),
            )
            .firstOrNull;

        if (counterpart != null) {
          counterpartWalletId = counterpart.walletId;
        }
      }

      final bool isSystemTransaction =
          transaction.debtId != null && transaction.debtId! > 0;

      return TransactionFormOutput(
        categories: categories,
        wallets: wallets,
        initialTransaction: transaction,
        isSystemTransaction: isSystemTransaction,
        counterpartWalletId: counterpartWalletId,
      );
    } else {
      return TransactionFormOutput(categories: categories, wallets: wallets);
    }
  }
}
