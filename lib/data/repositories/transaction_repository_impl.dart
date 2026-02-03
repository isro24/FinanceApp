import 'dart:async';
import 'package:finance_app/data/datasources/local/transaction_local_datasource.dart';
import 'package:finance_app/data/models/transaction_model.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/events/domain_event.dart';
import 'package:finance_app/domain/events/transaction_events.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionLocalDataSource localDataSource;
  final _controller = StreamController<DomainEvent>.broadcast();

  TransactionRepositoryImpl(this.localDataSource);

  @override
  Stream<DomainEvent> get onTransactionChange => _controller.stream;

  @override
  Future<List<TransactionEntity>> getTransactions() async {
    final result = await localDataSource.getTransactions();
    return result.map((m) => m.toEntity()).toList();
  }

  @override
  Future<TransactionEntity> getTransactionById(int id) async {
    final result = await localDataSource.getTransactionById(id);
    return result.toEntity();
  }

  @override
  Future<TransactionEntity?> getTransactionByDebtId(int debtId) async {
    final result = await localDataSource.getTransactionByDebtId(debtId);
    return result?.toEntity();
  }

  @override
  Future<List<TransactionEntity>> getTransactionsListByDebtId(
    int debtId,
  ) async {
    final result = await localDataSource.getTransactionsListByDebtId(debtId);
    return result.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> addTransaction(TransactionEntity transaction) async {
    await localDataSource.addTransaction(transaction.toModel());
    _controller.add(TransactionCreated(transaction));
  }

  @override
  Future<void> updateTransaction(TransactionEntity transaction) async {
    await localDataSource.updateTransaction(transaction.toModel());
    _controller.add(TransactionUpdated(transaction));
  }

  @override
  Future<void> deleteTransaction(int id) async {
    await localDataSource.deleteTransaction(id);
    _controller.add(TransactionDeleted(id));
  }

  @override
  Future<void> deleteTransactionByDebtId(int debtId) async {
    await localDataSource.deleteTransactionByDebtId(debtId);
    _controller.add(TransactionDeleted(-1));
  }
}
