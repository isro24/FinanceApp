import 'package:finance_app/core/constants/debt_constants.dart';
import 'package:finance_app/core/enums/category_type.dart';
import 'package:finance_app/core/enums/debt_type.dart';
import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/domain/entities/debt_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/repositories/category_repository.dart';
import 'package:finance_app/domain/repositories/debt_repository.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';
import 'package:finance_app/domain/usecases/debt/create_debt_transaction_usecase.dart';
import 'package:finance_app/domain/usecases/debt/pay_debt_usecase.dart';

class SaveDebtUseCase {
  final DebtRepository _debtRepository;
  final TransactionRepository _transactionRepository;
  final CategoryRepository _categoryRepository;
  final CreateDebtTransactionUseCase _createDebtTransactionUseCase;
  final PayDebtUseCase _payDebtUseCase;

  SaveDebtUseCase({
    required DebtRepository debtRepository,
    required TransactionRepository transactionRepository,
    required CategoryRepository categoryRepository,
    required CreateDebtTransactionUseCase createDebtTransactionUseCase,
    required PayDebtUseCase payDebtUseCase,
  }) : _debtRepository = debtRepository,
       _transactionRepository = transactionRepository,
       _categoryRepository = categoryRepository,
       _createDebtTransactionUseCase = createDebtTransactionUseCase,
       _payDebtUseCase = payDebtUseCase;

  Future<void> execute(DebtEntity debt) async {
    if (debt.id != null) {
      final oldDebt = await _debtRepository.getDebtById(debt.id!);
      await _debtRepository.updateDebt(debt);

      if (oldDebt != null) {
        final linkedTransaction = await _transactionRepository
            .getTransactionByDebtId(debt.id!);

        if (linkedTransaction != null) {
          final isDebt = debt.type == DebtType.debt;
          final newType = isDebt
              ? TransactionType.income
              : TransactionType.expense;
          final newCategoryType = isDebt
              ? CategoryType.income
              : CategoryType.expense;
          final newCategoryName = isDebt
              ? DebtConstants.categoryReceiveDebt
              : DebtConstants.categoryGiveCredit;

          final categories = await _categoryRepository.getCategories();
          int categoryId = linkedTransaction.categoryId;
          try {
            final match = categories.firstWhere(
              (c) => c.name == newCategoryName && c.type == newCategoryType,
            );
            categoryId = match.id;
          } catch (e) {
            //
          }

          final updatedTransaction = TransactionEntity(
            id: linkedTransaction.id,
            amount: debt.amount,
            type: newType,
            categoryId: categoryId,
            walletId: linkedTransaction.walletId,
            date: debt.createdAt,
            note: 'Awal: ${debt.title} (${debt.personName})',
            debtId: linkedTransaction.debtId,
          );

          await _transactionRepository.updateTransaction(updatedTransaction);
        }

        if (oldDebt.isPaid != debt.isPaid) {
          await _payDebtUseCase.execute(debt.id!, debt.isPaid);
        }
      }
    } else {
      final newId = await _debtRepository.addDebt(debt);

      final isDebt = debt.type == DebtType.debt;
      final categoryName = isDebt
          ? DebtConstants.categoryReceiveDebt
          : DebtConstants.categoryGiveCredit;
      final type = isDebt ? TransactionType.income : TransactionType.expense;

      await _createDebtTransactionUseCase.execute(
        debtId: newId,
        amount: debt.amount,
        type: type,
        categoryName: categoryName,
        note: 'Awal: ${debt.title} (${debt.personName})',
        date: debt.createdAt,
      );

      if (debt.isPaid) {
        await _payDebtUseCase.execute(newId, true);
      }
    }
  }
}
