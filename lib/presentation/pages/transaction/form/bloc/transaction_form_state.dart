import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';

sealed class TransactionFormState extends Equatable {
  const TransactionFormState();

  @override
  List<Object?> get props => [];
}

final class TransactionFormInitial extends TransactionFormState {
  const TransactionFormInitial();
}

final class TransactionFormLoading extends TransactionFormState {
  const TransactionFormLoading();
}

final class TransactionFormLoaded extends TransactionFormState {
  final List<CategoryEntity> categories;
  final List<WalletEntity> wallets;
  final TransactionEntity? initialTransaction;
  final bool isSystemTransaction;
  final String? sourceWalletName;
  final String? targetWalletName;
  final int? counterpartWalletId;

  const TransactionFormLoaded({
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

  TransactionFormLoaded copyWith({
    List<CategoryEntity>? categories,
    List<WalletEntity>? wallets,
    TransactionEntity? initialTransaction,
    bool? isSystemTransaction,
    String? sourceWalletName,
    String? targetWalletName,
    int? counterpartWalletId,
  }) {
    return TransactionFormLoaded(
      categories: categories ?? this.categories,
      wallets: wallets ?? this.wallets,
      initialTransaction: initialTransaction ?? this.initialTransaction,
      isSystemTransaction: isSystemTransaction ?? this.isSystemTransaction,
      sourceWalletName: sourceWalletName ?? this.sourceWalletName,
      targetWalletName: targetWalletName ?? this.targetWalletName,
      counterpartWalletId: counterpartWalletId ?? this.counterpartWalletId,
    );
  }
}

final class TransactionFormActionSuccess extends TransactionFormState {
  final String message;
  const TransactionFormActionSuccess(this.message);

  @override
  List<Object> get props => [message];
}

final class TransactionFormError extends TransactionFormState {
  final String message;
  const TransactionFormError(this.message);

  @override
  List<Object> get props => [message];
}
