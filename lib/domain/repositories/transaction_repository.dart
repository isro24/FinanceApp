import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/events/domain_event.dart';

abstract class TransactionRepository {
  Future<List<TransactionEntity>> getTransactions();
  Future<TransactionEntity> getTransactionById(int id);
  Future<TransactionEntity?> getTransactionByDebtId(int debtId);
  Future<List<TransactionEntity>> getTransactionsListByDebtId(int debtId);
  Future<void> addTransaction(TransactionEntity transaction);
  Future<void> updateTransaction(TransactionEntity transaction);
  Future<void> deleteTransaction(int id);
  Future<void> deleteTransactionByDebtId(int debtId);
  Stream<DomainEvent> get onTransactionChange;
}
