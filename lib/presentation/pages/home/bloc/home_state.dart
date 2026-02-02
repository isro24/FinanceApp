import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';

sealed class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

final class HomeInitial extends HomeState {
  const HomeInitial();
}

final class HomeLoading extends HomeState {
  const HomeLoading();
}

final class HomeLoaded extends HomeState {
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
  final bool showBalance;

  const HomeLoaded({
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
    required this.showBalance,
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
    showBalance,
  ];

  HomeLoaded copyWith({
    int? balance,
    int? income,
    int? expense,
    int? transactionCount,
    int? avgExpense,
    TransactionEntity? maxExpenseTransaction,
    String? maxExpenseCategoryName,
    List<TransactionEntity>? recentTransactions,
    Map<int, CategoryEntity>? categoriesMap,
    bool? showBalance,
  }) {
    return HomeLoaded(
      balance: balance ?? this.balance,
      income: income ?? this.income,
      expense: expense ?? this.expense,
      transactionCount: transactionCount ?? this.transactionCount,
      avgExpense: avgExpense ?? this.avgExpense,
      maxExpenseTransaction:
          maxExpenseTransaction ?? this.maxExpenseTransaction,
      maxExpenseCategoryName:
          maxExpenseCategoryName ?? this.maxExpenseCategoryName,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      categoriesMap: categoriesMap ?? this.categoriesMap,
      wallets: wallets,
      showBalance: showBalance ?? this.showBalance,
    );
  }
}

final class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);

  @override
  List<Object> get props => [message];
}
