import 'package:finance_app/domain/repositories/wallet_repository.dart';

class DeleteWalletUseCase {
  final WalletRepository _repository;

  DeleteWalletUseCase(this._repository);

  Future<void> execute(int id) async {
    await _repository.deleteWallet(id);
  }
}
