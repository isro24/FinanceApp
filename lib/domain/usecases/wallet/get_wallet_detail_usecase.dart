import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/domain/repositories/category_repository.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';
import 'package:finance_app/domain/repositories/wallet_repository.dart';
import 'package:finance_app/domain/usecases/outputs/wallet_detail_output.dart';

class GetWalletDetailUseCase {
  final WalletRepository _repository;
  final TransactionRepository _transactionRepository;
  final CategoryRepository _categoryRepository;

  GetWalletDetailUseCase(
    this._repository,
    this._transactionRepository,
    this._categoryRepository,
  );

  Future<WalletDetailOutput?> execute(int walletId) async {
    final wallet = await _repository.getWalletById(walletId);
    if (wallet == null) return null;

    final allTransactions = await _transactionRepository.getTransactions();
    final walletTransactions = allTransactions
        .where((t) => t.walletId == walletId && t.debtId == null)
        .toList();

    final categories = await _categoryRepository.getCategories();

    walletTransactions.sort((a, b) => b.date.compareTo(a.date));

    double income = 0;
    double expense = 0;

    for (final t in walletTransactions) {
      if (t.type == TransactionType.income) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }

    return WalletDetailOutput(
      wallet: wallet,
      transactions: walletTransactions,
      categories: categories,
      totalIncome: income,
      totalExpense: expense,
    );
  }
}
