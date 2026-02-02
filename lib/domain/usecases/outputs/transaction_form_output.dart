import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';

class TransactionFormOutput extends Equatable {
  final List<CategoryEntity> categories;
  final List<WalletEntity> wallets;
  final TransactionEntity? initialTransaction;
  final bool isSystemTransaction;
  final String? sourceWalletName;
  final String? targetWalletName;
  final int? counterpartWalletId;

  const TransactionFormOutput({
    required this.categories,
    required this.wallets,
    this.initialTransaction,
    this.isSystemTransaction = false,
    this.sourceWalletName,
    this.targetWalletName,
    this.counterpartWalletId,
  });

  @override
  List<Object?> get props => [
    categories,
    wallets,
    initialTransaction,
    isSystemTransaction,
    sourceWalletName,
    targetWalletName,
    counterpartWalletId,
  ];
}
