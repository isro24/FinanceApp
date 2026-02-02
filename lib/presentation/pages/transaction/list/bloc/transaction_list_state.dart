import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';

sealed class TransactionListState extends Equatable {
  const TransactionListState();

  @override
  List<Object?> get props => [];
}

final class TransactionListInitial extends TransactionListState {
  const TransactionListInitial();
}

final class TransactionListLoading extends TransactionListState {
  const TransactionListLoading();
}

final class TransactionListLoaded extends TransactionListState {
  final List<TransactionEntity> transactions;
  final Map<int, CategoryEntity> categoriesMap;
  final Map<int, WalletEntity> walletsMap;
  final double totalIncome;
  final double totalExpense;
  final String searchQuery;
  final DateTime? filterMonth;
  final DateTime? filterDate;
  final String filterType;
  final String sortOption;

  const TransactionListLoaded({
    required this.transactions,
    required this.categoriesMap,
    required this.walletsMap,
    required this.totalIncome,
    required this.totalExpense,
    this.searchQuery = '',
    this.filterMonth,
    this.filterDate,
    this.filterType = 'all',
    this.sortOption = 'date_desc',
  });

  @override
  List<Object?> get props => [
    transactions,
    categoriesMap,
    walletsMap,
    totalIncome,
    totalExpense,
    searchQuery,
    filterMonth,
    filterDate,
    filterType,
    sortOption,
  ];

  TransactionListLoaded copyWith({
    List<TransactionEntity>? transactions,
    Map<int, CategoryEntity>? categoriesMap,
    Map<int, WalletEntity>? walletsMap,
    double? totalIncome,
    double? totalExpense,
    String? searchQuery,
    DateTime? filterMonth,
    DateTime? filterDate,
    String? filterType,
    String? sortOption,
  }) {
    return TransactionListLoaded(
      transactions: transactions ?? this.transactions,
      categoriesMap: categoriesMap ?? this.categoriesMap,
      walletsMap: walletsMap ?? this.walletsMap,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      searchQuery: searchQuery ?? this.searchQuery,
      filterMonth: filterMonth ?? this.filterMonth,
      filterDate: filterDate ?? this.filterDate,
      filterType: filterType ?? this.filterType,
      sortOption: sortOption ?? this.sortOption,
    );
  }
}

final class TransactionListError extends TransactionListState {
  final String message;
  const TransactionListError(this.message);

  @override
  List<Object> get props => [message];
}
