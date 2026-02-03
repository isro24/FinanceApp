import 'package:finance_app/core/db/database_helper.dart';
import 'package:finance_app/data/models/transaction_model.dart';

class TransactionLocalDataSource {
  final DatabaseHelper _databaseHelper;

  TransactionLocalDataSource(this._databaseHelper);

  Future<List<TransactionModel>> getTransactions() async {
    final db = await _databaseHelper.database;
    final result = await db.query('transactions', orderBy: 'date DESC');

    return result
        .map((e) => TransactionModel.fromMap(_mapColumnNames(e)))
        .toList();
  }

  Future<TransactionModel> getTransactionById(int id) async {
    final db = await _databaseHelper.database;
    final result = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) {
      throw Exception('Transaction not found');
    }
    return TransactionModel.fromMap(_mapColumnNames(result.first));
  }

  Future<TransactionModel?> getTransactionByDebtId(int debtId) async {
    final db = await _databaseHelper.database;
    final result = await db.query(
      'transactions',
      where: 'debt_id = ?',
      whereArgs: [debtId],
    );
    if (result.isEmpty) return null;
    return TransactionModel.fromMap(_mapColumnNames(result.first));
  }

  Future<List<TransactionModel>> getTransactionsListByDebtId(int debtId) async {
    final db = await _databaseHelper.database;
    final result = await db.query(
      'transactions',
      where: 'debt_id = ?',
      whereArgs: [debtId],
      orderBy: 'date DESC',
    );
    return result
        .map((e) => TransactionModel.fromMap(_mapColumnNames(e)))
        .toList();
  }

  Future<void> deleteTransactionByDebtId(int debtId) async {
    final db = await _databaseHelper.database;
    await db.delete('transactions', where: 'debt_id = ?', whereArgs: [debtId]);
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    final db = await _databaseHelper.database;
    await db.insert('transactions', transaction.toMap());
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    final db = await _databaseHelper.database;
    await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<void> deleteTransaction(int id) async {
    final db = await _databaseHelper.database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Map<String, dynamic> _mapColumnNames(Map<String, dynamic> row) {
    return {
      'id': row['id'],
      'amount': row['amount'],
      'type': row['type'],
      'category_id': row['category_id'],
      'wallet_id': row['wallet_id'],
      'debt_id': row['debt_id'],
      'date': row['date'],
      'note': row['note'],
      'created_at': row['created_at'],
    };
  }
}
