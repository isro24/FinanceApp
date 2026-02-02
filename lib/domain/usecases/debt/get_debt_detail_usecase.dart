import 'package:finance_app/domain/entities/debt_entity.dart';
import 'package:finance_app/domain/repositories/debt_repository.dart';

class GetDebtDetailUseCase {
  final DebtRepository _repository;

  GetDebtDetailUseCase(this._repository);

  Future<DebtEntity?> execute(int id) async {
    return await _repository.getDebtById(id);
  }
}
