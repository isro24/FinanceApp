import 'package:finance_app/data/datasources/local/debt_local_datasource.dart';
import 'package:finance_app/data/models/debt_model.dart';
import 'package:finance_app/domain/entities/debt_entity.dart';
import 'package:finance_app/domain/repositories/debt_repository.dart';

class DebtRepositoryImpl implements DebtRepository {
  final DebtLocalDataSource localDataSource;

  DebtRepositoryImpl(this.localDataSource);

  @override
  Future<List<DebtEntity>> getDebts() async {
    final result = await localDataSource.getDebts();
    return result.map((m) => m.toEntity()).toList();
  }

  @override
  Future<DebtEntity?> getDebtById(int id) async {
    final result = await localDataSource.getDebtById(id);
    return result?.toEntity();
  }

  @override
  Future<int> addDebt(DebtEntity debt) async {
    return localDataSource.addDebt(debt.toModel());
  }

  @override
  Future<void> updateDebt(DebtEntity debt) async {
    return localDataSource.updateDebt(debt.toModel());
  }

  @override
  Future<void> deleteDebt(int id) async {
    return localDataSource.deleteDebt(id);
  }
}
