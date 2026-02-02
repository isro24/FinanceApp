import 'package:equatable/equatable.dart';
import 'package:finance_app/domain/entities/debt_entity.dart';

class DebtListOutput extends Equatable {
  final List<DebtEntity> debts;
  final double totalDebt;
  final double totalCredit;

  const DebtListOutput({
    required this.debts,
    required this.totalDebt,
    required this.totalCredit,
  });

  @override
  List<Object?> get props => [debts, totalDebt, totalCredit];
}
