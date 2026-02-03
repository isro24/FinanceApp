import 'package:finance_app/core/enums/category_type.dart';
import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';
import 'package:finance_app/domain/usecases/outputs/analytic_stats_output.dart';
import 'package:finance_app/domain/repositories/budget_repository.dart';
import 'package:finance_app/domain/repositories/category_repository.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';
import 'package:finance_app/domain/repositories/wallet_repository.dart';
import 'package:intl/intl.dart';

class GetAnalyticStatsUseCase {
  final TransactionRepository _transactionRepository;
  final CategoryRepository _categoryRepository;
  final BudgetRepository _budgetRepository;
  final WalletRepository _walletRepository;

  GetAnalyticStatsUseCase({
    required TransactionRepository transactionRepository,
    required CategoryRepository categoryRepository,
    required BudgetRepository budgetRepository,
    required WalletRepository walletRepository,
  }) : _transactionRepository = transactionRepository,
       _categoryRepository = categoryRepository,
       _budgetRepository = budgetRepository,
       _walletRepository = walletRepository;

  Future<AnalyticStatsOutput> execute(DateTime budgetMonth) async {
    final all = await _transactionRepository.getTransactions();
    final transactions = all.where((t) => t.debtId == null).toList();
    final categories = await _categoryRepository.getCategories();
    final budgets = await _budgetRepository.getBudgets(
      budgetMonth.month,
      budgetMonth.year,
    );
    final wallets = await _walletRepository.getWallets();

    return _calculateFullAnalytics(
      transactions,
      categories,
      budgets,
      wallets,
      budgetMonth,
    );
  }

  AnalyticStatsOutput _calculateFullAnalytics(
    List<TransactionEntity> transactions,
    List<CategoryEntity> categories,
    List<dynamic> budgets,
    List<WalletEntity> wallets,
    DateTime budgetMonth,
  ) {
    final now = DateTime.now();
    final startOfCurrentMonth = DateTime(now.year, now.month, 1);

    final expenseMap = <String, double>{};
    double totalExp = 0;

    for (final t in transactions) {
      if (t.categoryId == 0) continue;

      final category = categories.firstWhere(
        (c) => c.id == t.categoryId,
        orElse: () =>
            CategoryEntity(id: 0, name: 'Lainnya', type: CategoryType.expense),
      );

      if (category.isSystem) continue;

      if (t.type == TransactionType.expense &&
          t.date.isAfter(
            startOfCurrentMonth.subtract(const Duration(seconds: 1)),
          )) {
        expenseMap.update(
          category.name,
          (value) => value + t.amount,
          ifAbsent: () => t.amount.toDouble(),
        );
        totalExp += t.amount;
      }
    }

    final sortedExpenseEntries = expenseMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final List<double> incomeSpots = [];
    final List<double> expenseSpots = [];
    final List<DateTime> dates = [];

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateStart = DateTime(date.year, date.month, date.day);
      final dateEnd = dateStart.add(const Duration(days: 1));

      dates.add(dateStart);

      double dailyIncome = 0;
      double dailyExpense = 0;

      for (final t in transactions) {
        if (t.categoryId == 0) continue;

        if (t.date.isAfter(dateStart.subtract(const Duration(seconds: 1))) &&
            t.date.isBefore(dateEnd)) {
          final category = categories.firstWhere(
            (c) => c.id == t.categoryId,
            orElse: () => CategoryEntity(
              id: 0,
              name: 'Lainnya',
              type: t.type == TransactionType.income
                  ? CategoryType.income
                  : CategoryType.expense,
            ),
          );

          if (category.isSystem) continue;

          if (t.type == TransactionType.income) dailyIncome += t.amount;
          if (t.type == TransactionType.expense) dailyExpense += t.amount;
        }
      }
      incomeSpots.add(dailyIncome);
      expenseSpots.add(dailyExpense);
    }

    final startOfBudgetMonth = DateTime(budgetMonth.year, budgetMonth.month, 1);
    final endOfBudgetMonth = DateTime(
      budgetMonth.year,
      budgetMonth.month + 1,
      0,
    );
    final List<BudgetVsSpending> budgetVsSpendingData = [];
    double totalBudgetAmount = 0;
    double totalSpentInBudgetMonth = 0;

    for (final budget in budgets) {
      double spent = 0;
      for (final t in transactions) {
        if (t.type == TransactionType.expense &&
            t.categoryId == budget.categoryId &&
            t.date.isAfter(
              startOfBudgetMonth.subtract(const Duration(seconds: 1)),
            ) &&
            t.date.isBefore(endOfBudgetMonth.add(const Duration(days: 1)))) {
          spent += t.amount;
        }
      }

      final category = categories.firstWhere(
        (c) => c.id == budget.categoryId,
        orElse: () =>
            CategoryEntity(id: 0, name: 'Unkown', type: CategoryType.expense),
      );

      budgetVsSpendingData.add(
        BudgetVsSpending(
          categoryName: category.name,
          budget: budget.amount.toDouble(),
          spent: spent,
        ),
      );

      totalBudgetAmount += budget.amount;
      totalSpentInBudgetMonth += spent;
    }

    budgetVsSpendingData.sort((a, b) => b.budget.compareTo(a.budget));

    String insight;
    if (sortedExpenseEntries.isNotEmpty) {
      final topCat = sortedExpenseEntries.first;
      final percentage = (topCat.value / totalExp * 100).toStringAsFixed(1);
      final formattedAmount = NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp ',
        decimalDigits: 0,
      ).format(topCat.value);

      insight =
          'Kategori ${topCat.key} adalah pengeluaran terbesar Anda bulan ini dengan total $formattedAmount ($percentage% dari total pengeluaran).';
    } else {
      insight =
          'Belum ada data pengeluaran yang cukup untuk memberikan insight.';
    }

    final expenseByWallet = <String, double>{};
    for (final t in transactions) {
      if (t.categoryId == 0) continue;

      final category = categories.firstWhere(
        (c) => c.id == t.categoryId,
        orElse: () => CategoryEntity(
          id: 0,
          name: 'Lainnya',
          type: t.type == TransactionType.income
              ? CategoryType.income
              : CategoryType.expense,
        ),
      );

      if (category.isSystem) continue;

      if (t.type == TransactionType.expense &&
          t.date.isAfter(
            startOfCurrentMonth.subtract(const Duration(seconds: 1)),
          )) {
        final wallet = wallets.firstWhere(
          (w) => w.id == t.walletId,
          orElse: () => WalletEntity(
            id: 0,
            name: 'Unknown',
            balance: 0,
            createdAt: DateTime.now(),
          ),
        );
        expenseByWallet.update(
          wallet.name,
          (value) => value + t.amount,
          ifAbsent: () => t.amount.toDouble(),
        );
      }
    }

    return AnalyticStatsOutput(
      expenseByCategory: Map.fromEntries(sortedExpenseEntries),
      totalExpense: totalExp,
      weeklyIncome: incomeSpots,
      weeklyExpense: expenseSpots,
      weeklyDates: dates,
      budgetVsSpendingData: budgetVsSpendingData.take(5).toList(),
      totalBudget: totalBudgetAmount,
      totalBudgetSpent: totalSpentInBudgetMonth,
      selectedBudgetMonth: budgetMonth,
      expenseByWallet: expenseByWallet,
      insightMessage: insight,
    );
  }
}
