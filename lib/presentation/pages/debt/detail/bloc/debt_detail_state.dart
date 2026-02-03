import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/debt_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';

abstract class DebtDetailState extends Equatable {
  const DebtDetailState();

  @override
  List<Object?> get props => [];
}

class DebtDetailInitial extends DebtDetailState {}

class DebtDetailLoading extends DebtDetailState {}

class DebtDetailLoaded extends DebtDetailState {
  final DebtEntity debt;
  final List<TransactionEntity> transactions;

  const DebtDetailLoaded({required this.debt, required this.transactions});

  @override
  List<Object?> get props => [debt, transactions];
}

class DebtDetailError extends DebtDetailState {
  final String message;

  const DebtDetailError(this.message);

  @override
  List<Object?> get props => [message];
}

class DebtDeletedSuccess extends DebtDetailState {}
