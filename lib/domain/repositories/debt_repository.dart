import 'package:finance_app/domain/entities/debt_entity.dart';

abstract class DebtRepository {
  Future<List<DebtEntity>> getDebts();
  Future<DebtEntity?> getDebtById(int id);
  Future<int> addDebt(DebtEntity debt);
  Future<void> updateDebt(DebtEntity debt);
  Future<void> deleteDebt(int id);
}
