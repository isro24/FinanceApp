import 'package:finance_app/core/db/database_helper.dart';
import 'package:finance_app/data/models/budget_model.dart';
import 'package:sqflite/sqflite.dart';

class BudgetLocalDataSource {
  final DatabaseHelper _databaseHelper;

  BudgetLocalDataSource(this._databaseHelper);

  Future<List<BudgetModel>> getBudgets(int month, int year) async {
    final db = await _databaseHelper.database;
    final result = await db.query(
      'budgets',
      where: 'month = ? AND year = ?',
      whereArgs: [month, year],
    );
    return result.map((e) => BudgetModel.fromMap(e)).toList();
  }

  Future<BudgetModel?> getBudgetByCategory(
    int categoryId,
    int month,
    int year,
  ) async {
    final db = await _databaseHelper.database;
    final result = await db.query(
      'budgets',
      where: 'category_id = ? AND month = ? AND year = ?',
      whereArgs: [categoryId, month, year],
    );
    if (result.isEmpty) return null;
    return BudgetModel.fromMap(result.first);
  }

  Future<void> setBudget(BudgetModel budget) async {
    final db = await _databaseHelper.database;

    if (budget.id != 0) {
      await db.update(
        'budgets',
        budget.toMap(),
        where: 'id = ?',
        whereArgs: [budget.id],
      );
    } else {
      await db.insert(
        'budgets',
        budget.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> deleteBudget(int id) async {
    final db = await _databaseHelper.database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }
}
