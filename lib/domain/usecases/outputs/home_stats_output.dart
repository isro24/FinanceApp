import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';

class HomeStatsOutput extends Equatable {
  final int balance;
  final int income;
  final int expense;
  final int transactionCount;
  final int avgExpense;
  final TransactionEntity? maxExpenseTransaction;
  final String? maxExpenseCategoryName;
  final List<TransactionEntity> recentTransactions;
  final Map<int, CategoryEntity> categoriesMap;
  final List<WalletEntity> wallets;

  const HomeStatsOutput({
    required this.balance,
    required this.income,
    required this.expense,
    required this.transactionCount,
    required this.avgExpense,
    this.maxExpenseTransaction,
    this.maxExpenseCategoryName,
    required this.recentTransactions,
    required this.categoriesMap,
    required this.wallets,
  });

  @override
  List<Object?> get props => [
    balance,
    income,
    expense,
    transactionCount,
    avgExpense,
    maxExpenseTransaction,
    maxExpenseCategoryName,
    recentTransactions,
    categoriesMap,
    wallets,
  ];
}
