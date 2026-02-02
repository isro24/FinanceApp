import 'package:finance_app/core/db/database_helper.dart';
import 'package:finance_app/data/models/wallet_model.dart';

class WalletLocalDataSource {
  final DatabaseHelper _dbHelper;

  WalletLocalDataSource(this._dbHelper);

  Future<List<WalletModel>> getWallets() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'wallets',
      orderBy: 'id ASC',
    );
    return List.generate(maps.length, (i) => WalletModel.fromMap(maps[i]));
  }

  Future<WalletModel?> getWalletById(int id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'wallets',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return WalletModel.fromMap(maps.first);
  }

  Future<int> addWallet(WalletModel wallet) async {
    final db = await _dbHelper.database;
    return await db.insert('wallets', wallet.toMap()..remove('id'));
  }

  Future<void> updateWallet(WalletModel wallet) async {
    final db = await _dbHelper.database;
    await db.update(
      'wallets',
      wallet.toMap(),
      where: 'id = ?',
      whereArgs: [wallet.id],
    );
  }

  Future<void> deleteWallet(int id) async {
    final db = await _dbHelper.database;
    await db.delete('wallets', where: 'id = ?', whereArgs: [id]);
  }
}
