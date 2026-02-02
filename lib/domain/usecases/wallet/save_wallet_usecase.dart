import 'package:finance_app/domain/entities/wallet_entity.dart';
import 'package:finance_app/domain/repositories/wallet_repository.dart';

class SaveWalletUseCase {
  final WalletRepository _repository;

  SaveWalletUseCase(this._repository);

  Future<void> execute(WalletEntity wallet) async {
    if (wallet.id > 0) {
      await _repository.updateWallet(wallet);
    } else {
      await _repository.addWallet(wallet);
    }
  }
}
