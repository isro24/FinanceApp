import 'package:finance_app/data/datasources/local/wallet_local_datasource.dart';
import 'package:finance_app/data/models/wallet_model.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';
import 'package:finance_app/domain/repositories/wallet_repository.dart';

class WalletRepositoryImpl implements WalletRepository {
  final WalletLocalDataSource _dataSource;

  WalletRepositoryImpl(this._dataSource);

  @override
  Future<List<WalletEntity>> getWallets() async {
    final result = await _dataSource.getWallets();
    return result.map((m) => m.toEntity()).toList();
  }

  @override
  Future<WalletEntity?> getWalletById(int id) async {
    final result = await _dataSource.getWalletById(id);
    return result?.toEntity();
  }

  @override
  Future<void> addWallet(WalletEntity wallet) async {
    await _dataSource.addWallet(wallet.toModel());
  }

  @override
  Future<void> updateWallet(WalletEntity wallet) async {
    await _dataSource.updateWallet(wallet.toModel());
  }

  @override
  Future<void> deleteWallet(int id) async {
    await _dataSource.deleteWallet(id);
  }
}
