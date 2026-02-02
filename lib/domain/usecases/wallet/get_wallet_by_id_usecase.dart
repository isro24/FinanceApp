import 'package:finance_app/domain/entities/wallet_entity.dart';
import 'package:finance_app/domain/repositories/wallet_repository.dart';

class GetWalletByIdUseCase {
  final WalletRepository _repository;

  GetWalletByIdUseCase(this._repository);

  Future<WalletEntity?> execute(int id) {
    return _repository.getWalletById(id);
  }
}
