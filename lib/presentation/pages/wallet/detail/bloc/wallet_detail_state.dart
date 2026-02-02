import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';

abstract class WalletDetailState extends Equatable {
  const WalletDetailState();

  @override
  List<Object?> get props => [];
}

class WalletDetailInitial extends WalletDetailState {}

class WalletDetailLoading extends WalletDetailState {}

class WalletDetailLoaded extends WalletDetailState {
  final WalletEntity wallet;
  final List<TransactionEntity> transactions;
  final List<CategoryEntity> categories;
  final int totalIncome;
  final int totalExpense;

  const WalletDetailLoaded({
    required this.wallet,
    required this.transactions,
    required this.categories,
    required this.totalIncome,
    required this.totalExpense,
  });

  @override
  List<Object?> get props => [
    wallet,
    transactions,
    categories,
    totalIncome,
    totalExpense,
  ];
}

class WalletDetailError extends WalletDetailState {
  final String message;

  const WalletDetailError(this.message);

  @override
  List<Object?> get props => [message];
}

class WalletDetailActionSuccess extends WalletDetailState {
  final String message;

  const WalletDetailActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}
