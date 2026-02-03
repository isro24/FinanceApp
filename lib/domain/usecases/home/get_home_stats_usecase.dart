import 'package:finance_app/domain/usecases/outputs/home_stats_output.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';
import 'package:finance_app/domain/repositories/category_repository.dart';
import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/domain/repositories/wallet_repository.dart';

class GetHomeStatsUseCase {
  final TransactionRepository _transactionRepository;
  final CategoryRepository _categoryRepository;
  final WalletRepository _walletRepository;

  GetHomeStatsUseCase({
    required TransactionRepository transactionRepository,
    required CategoryRepository categoryRepository,
    required WalletRepository walletRepository,
  }) : _transactionRepository = transactionRepository,
       _categoryRepository = categoryRepository,
       _walletRepository = walletRepository;

  Future<HomeStatsOutput> execute() async {
    final transactions = await _transactionRepository.getTransactions();
    final categories = await _categoryRepository.getCategories();
    final wallets = await _walletRepository.getWallets();

    final int balance = wallets.fold(0, (sum, wallet) => sum + wallet.balance);

    final map = <int, CategoryEntity>{};
    for (final c in categories) {
      map[c.id] = c;
    }

    int income = 0;
    int expense = 0;
    for (final t in transactions) {
      if (t.categoryId == 0) continue;
      if (t.debtId != null) continue;

      final category = map[t.categoryId];
      if (category?.isSystem == true) continue;

      if (t.type == TransactionType.income) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }

    final now = DateTime.now();
    final monthTransactions = transactions.where((t) {
      final isSameMonth = t.date.year == now.year && t.date.month == now.month;
      final isNotSystem = map[t.categoryId]?.isSystem != true;
      final isNotZeroCategory = t.categoryId != 0;
      final isNotDebt = t.debtId == null;
      return isSameMonth && isNotSystem && isNotZeroCategory && isNotDebt;
    }).toList();

    final expenseTransactions = monthTransactions
        .where((t) => t.type == TransactionType.expense)
        .toList();

    final avgExpense = expenseTransactions.isNotEmpty
        ? expenseTransactions.fold<int>(0, (sum, t) => sum + t.amount) ~/
              expenseTransactions.length
        : 0;

    final maxExpenseTransaction = expenseTransactions.isNotEmpty
        ? expenseTransactions.reduce(
            (curr, next) => curr.amount > next.amount ? curr : next,
          )
        : null;

    final maxExpCatName = maxExpenseTransaction != null
        ? map[maxExpenseTransaction.categoryId]?.name
        : null;

    final recentTransactions = transactions
        .where((t) => t.debtId == null)
        .take(5)
        .toList();

    return HomeStatsOutput(
      balance: balance,
      income: income,
      expense: expense,
      transactionCount: monthTransactions.length,
      avgExpense: avgExpense,
      maxExpenseTransaction: maxExpenseTransaction,
      maxExpenseCategoryName: maxExpCatName,
      recentTransactions: recentTransactions,
      categoriesMap: map,
      wallets: wallets,
    );
  }
}
