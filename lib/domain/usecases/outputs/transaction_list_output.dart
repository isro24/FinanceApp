import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';

class TransactionListOutput extends Equatable {
  final List<TransactionEntity> transactions;
  final Map<int, CategoryEntity> categoriesMap;
  final Map<int, WalletEntity> walletsMap;
  final double totalIncome;
  final double totalExpense;

  const TransactionListOutput({
    required this.transactions,
    required this.categoriesMap,
    required this.walletsMap,
    required this.totalIncome,
    required this.totalExpense,
  });

  @override
  List<Object?> get props => [
    transactions,
    categoriesMap,
    walletsMap,
    totalIncome,
    totalExpense,
  ];
}
