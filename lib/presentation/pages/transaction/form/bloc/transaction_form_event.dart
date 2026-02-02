import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';

sealed class TransactionFormEvent extends Equatable {
  const TransactionFormEvent();

  @override
  List<Object?> get props => [];
}

class InitializeTransactionForm extends TransactionFormEvent {
  final int? id;
  const InitializeTransactionForm({this.id});

  @override
  List<Object?> get props => [id];
}

class LoadFormCategories extends TransactionFormEvent {
  const LoadFormCategories();
}

class SaveTransaction extends TransactionFormEvent {
  final TransactionEntity transaction;
  const SaveTransaction(this.transaction);

  @override
  List<Object> get props => [transaction];
}

class SaveTransferTransaction extends TransactionFormEvent {
  final int amount;
  final String? note;
  final DateTime date;
  final int sourceWalletId;
  final int targetWalletId;

  const SaveTransferTransaction({
    required this.amount,
    this.note,
    required this.date,
    required this.sourceWalletId,
    required this.targetWalletId,
  });

  @override
  List<Object?> get props => [
    amount,
    note,
    date,
    sourceWalletId,
    targetWalletId,
  ];
}

class DeleteFormTransaction extends TransactionFormEvent {
  final int id;
  const DeleteFormTransaction(this.id);

  @override
  List<Object> get props => [id];
}
