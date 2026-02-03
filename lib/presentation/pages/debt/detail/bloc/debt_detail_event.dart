import 'package:equatable/equatable.dart';

abstract class DebtDetailEvent extends Equatable {
  const DebtDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadDebtDetail extends DebtDetailEvent {
  final int debtId;

  const LoadDebtDetail(this.debtId);

  @override
  List<Object?> get props => [debtId];
}

class DeleteDebtHistoryItem extends DebtDetailEvent {
  final int transactionId;
  final int debtId;

  const DeleteDebtHistoryItem({
    required this.transactionId,
    required this.debtId,
  });

  @override
  List<Object?> get props => [transactionId, debtId];
}

class DeleteDebt extends DebtDetailEvent {
  final int debtId;

  const DeleteDebt(this.debtId);

  @override
  List<Object?> get props => [debtId];
}
