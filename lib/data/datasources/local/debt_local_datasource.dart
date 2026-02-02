import 'package:finance_app/core/db/database_helper.dart';
import 'package:finance_app/data/models/debt_model.dart';

class DebtLocalDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<List<DebtModel>> getDebts() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('debts');
    return maps.map((map) => DebtModel.fromMap(map)).toList();
  }

  Future<DebtModel?> getDebtById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'debts',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return DebtModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> addDebt(DebtModel debt) async {
    final db = await _dbHelper.database;
    return await db.insert('debts', debt.toMap());
  }

  Future<void> updateDebt(DebtModel debt) async {
    final db = await _dbHelper.database;
    await db.update(
      'debts',
      debt.toMap(),
      where: 'id = ?',
      whereArgs: [debt.id],
    );
  }

  Future<void> deleteDebt(int id) async {
    final db = await _dbHelper.database;
    await db.delete('debts', where: 'id = ?', whereArgs: [id]);
  }
}
