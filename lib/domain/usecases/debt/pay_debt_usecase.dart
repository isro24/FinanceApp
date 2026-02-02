import 'package:finance_app/core/constants/debt_constants.dart';
import 'package:finance_app/core/enums/debt_type.dart';
import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/domain/repositories/debt_repository.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';
import 'package:finance_app/domain/usecases/debt/create_debt_transaction_usecase.dart';

class PayDebtUseCase {
  final DebtRepository _debtRepository;
  final TransactionRepository _transactionRepository;
  final CreateDebtTransactionUseCase _createDebtTransactionUseCase;

  PayDebtUseCase(
    this._debtRepository,
    this._transactionRepository,
    this._createDebtTransactionUseCase,
  );

  Future<void> execute(int id, bool isPaid) async {
    final debt = await _debtRepository.getDebtById(id);
    if (debt == null || debt.isPaid == isPaid) return;

    await _debtRepository.updateDebt(debt.copyWith(isPaid: isPaid));

    if (isPaid) {
      final isDebt = debt.type == DebtType.debt;
      final categoryName = isDebt
          ? DebtConstants.categoryPayDebt
          : DebtConstants.categoryReceiveCredit;
      final type = isDebt ? TransactionType.expense : TransactionType.income;

      await _createDebtTransactionUseCase.execute(
        debtId: id,
        amount: debt.amount,
        type: type,
        categoryName: categoryName,
        note: 'Pelunasan: ${debt.title} (${debt.personName})',
        date: DateTime.now(),
      );
    } else {
      await _transactionRepository.deleteTransactionByDebtId(id);

      final isDebt = debt.type == DebtType.debt;
      final categoryName = isDebt
          ? DebtConstants.categoryReceiveDebt
          : DebtConstants.categoryGiveCredit;
      final type = isDebt ? TransactionType.income : TransactionType.expense;

      await _createDebtTransactionUseCase.execute(
        debtId: id,
        amount: debt.amount,
        type: type,
        categoryName: categoryName,
        note: 'Awal: ${debt.title} (${debt.personName})',
        date: debt.createdAt,
      );
    }
  }
}
