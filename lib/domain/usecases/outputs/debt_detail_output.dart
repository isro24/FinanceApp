import 'package:finance_app/domain/entities/debt_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';

class DebtDetailOutput {
  final DebtEntity debt;
  final List<TransactionEntity> transactions;

  DebtDetailOutput({required this.debt, required this.transactions});
}
