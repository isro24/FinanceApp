import 'package:finance_app/core/enums/debt_type.dart';
import 'package:finance_app/domain/entities/debt_entity.dart';

import 'package:finance_app/domain/repositories/debt_repository.dart';
import 'package:finance_app/domain/usecases/outputs/debt_list_output.dart';

class GetDebtsUseCase {
  final DebtRepository _repository;

  GetDebtsUseCase(this._repository);

  Future<DebtListOutput> execute({
    String query = '',
    String sortOption = 'newest',
    String filterStatus = 'all',
    String filterType = 'all',
  }) async {
    final allDebts = await _repository.getDebts();

    var filtered = allDebts;
    if (filterStatus == 'paid') {
      filtered = filtered.where((d) => d.isPaid).toList();
    } else if (filterStatus == 'unpaid') {
      filtered = filtered.where((d) => !d.isPaid).toList();
    }

    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      filtered = filtered
          .where(
            (d) =>
                d.title.toLowerCase().contains(q) ||
                d.personName.toLowerCase().contains(q),
          )
          .toList();
    }

    final summary = _getDebtSummary(filtered);

    if (filterType == 'debt') {
      filtered = filtered.where((d) => d.type == DebtType.debt).toList();
    } else if (filterType == 'receivable' || filterType == 'credit') {
      filtered = filtered.where((d) => d.type == DebtType.credit).toList();
    }

    switch (sortOption) {
      case 'oldest':
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case 'highest':
        filtered.sort((a, b) => b.amount.compareTo(a.amount));
        break;
      case 'lowest':
        filtered.sort((a, b) => a.amount.compareTo(b.amount));
        break;
      case 'newest':
      default:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    return DebtListOutput(
      debts: filtered,
      totalDebt: (summary['totalDebt'] ?? 0).toDouble(),
      totalCredit: (summary['totalCredit'] ?? 0).toDouble(),
    );
  }

  Map<String, double> _getDebtSummary(List<DebtEntity> debts) {
    double totalDebt = 0;
    double totalCredit = 0;

    for (var debt in debts) {
      if (!debt.isPaid) {
        if (debt.type == DebtType.debt) {
          totalDebt += debt.amount;
        } else {
          totalCredit += debt.amount;
        }
      }
    }

    return {'totalDebt': totalDebt, 'totalCredit': totalCredit};
  }
}
