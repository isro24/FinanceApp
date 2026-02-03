import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/events/domain_event.dart';
import 'package:finance_app/domain/repositories/category_repository.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';
import 'package:finance_app/domain/repositories/wallet_repository.dart';
import 'package:finance_app/domain/usecases/outputs/transaction_list_output.dart';

class GetTransactionsUseCase {
  final TransactionRepository _repository;
  final CategoryRepository _categoryRepository;
  final WalletRepository _walletRepository;

  GetTransactionsUseCase(
    this._repository,
    this._categoryRepository,
    this._walletRepository,
  );

  Stream<DomainEvent> get onTransactionChange =>
      _repository.onTransactionChange;

  Future<TransactionListOutput> execute({
    String query = '',
    String sortOption = 'date_desc',
    String filterType = 'all',
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final all = await _repository.getTransactions();
    final categories = await _categoryRepository.getCategories();
    final wallets = await _walletRepository.getWallets();

    final categoriesMap = {for (var c in categories) c.id: c};
    final walletsMap = {for (var w in wallets) w.id: w};

    var filtered = all;

    filtered = filtered.where((t) => t.debtId == null).toList();

    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      filtered = filtered
          .where((t) => (t.note ?? '').toLowerCase().contains(q))
          .toList();
    }

    if (filterType != 'all') {
      if (filterType == 'transfer') {
        filtered = filtered.where((t) => t.categoryId == 0).toList();
      } else {
        final type = TransactionType.values.firstWhere(
          (e) => e.value == filterType,
          orElse: () => TransactionType.expense,
        );
        filtered = filtered.where((t) => t.type == type).toList();
      }
    }

    if (startDate != null && endDate != null) {
      filtered = filtered
          .where(
            (t) =>
                t.date.isAfter(
                  startDate.subtract(const Duration(seconds: 1)),
                ) &&
                t.date.isBefore(endDate.add(const Duration(days: 1))),
          )
          .toList();
    }

    switch (sortOption) {
      case 'amount_desc':
        filtered.sort((a, b) => b.amount.compareTo(a.amount));
        break;
      case 'amount_asc':
        filtered.sort((a, b) => a.amount.compareTo(b.amount));
        break;
      case 'date_asc':
        filtered.sort((a, b) => a.date.compareTo(b.date));
        break;
      case 'date_desc':
      default:
        filtered.sort((a, b) => b.date.compareTo(a.date));
        break;
    }

    double totalIncome = 0;
    double totalExpense = 0;
    final List<TransactionEntity> finalTransactions = [];

    for (final t in filtered) {
      final category = categoriesMap[t.categoryId];
      if (t.categoryId != 0 && category?.isSystem != true) {
        if (t.type == TransactionType.income) {
          totalIncome += t.amount;
        } else if (t.type == TransactionType.expense) {
          totalExpense += t.amount;
        }
      }
      finalTransactions.add(t);
    }

    return TransactionListOutput(
      transactions: finalTransactions,
      categoriesMap: categoriesMap,
      walletsMap: walletsMap,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
    );
  }

  Future<List<TransactionEntity>> getAllTransactions() async {
    return _repository.getTransactions();
  }
}
