import 'package:finance_app/domain/entities/wallet_entity.dart';

abstract class WalletRepository {
  Future<List<WalletEntity>> getWallets();
  Future<WalletEntity?> getWalletById(int id);
  Future<void> addWallet(WalletEntity wallet);
  Future<void> updateWallet(WalletEntity wallet);
  Future<void> deleteWallet(int id);
}
