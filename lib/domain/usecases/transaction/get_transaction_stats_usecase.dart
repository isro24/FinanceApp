import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';

class GetTransactionStatsUseCase {
  final TransactionRepository _repository;

  GetTransactionStatsUseCase(this._repository);

  Future<int> getTotalBalance() async {
    final transactions = await _repository.getTransactions();
    int income = 0;
    int expense = 0;
    for (final t in transactions) {
      if (t.type == TransactionType.income) {
        income += t.amount;
      } else if (t.type == TransactionType.expense) {
        expense += t.amount;
      }
    }
    return income - expense;
  }

  Future<int> getTotalIncome() async {
    final transactions = await _repository.getTransactions();
    int total = 0;
    for (final t in transactions) {
      if (t.type == TransactionType.income) {
        total += t.amount;
      }
    }
    return total;
  }

  Future<int> getTotalExpense() async {
    final transactions = await _repository.getTransactions();
    int total = 0;
    for (final t in transactions) {
      if (t.type == TransactionType.expense) {
        total += t.amount;
      }
    }
    return total;
  }
}
