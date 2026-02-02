import 'package:finance_app/domain/entities/wallet_entity.dart';
import 'package:finance_app/domain/repositories/wallet_repository.dart';

class GetWalletsUseCase {
  final WalletRepository _repository;

  GetWalletsUseCase(this._repository);

  Future<List<WalletEntity>> execute() {
    return _repository.getWallets();
  }
}
