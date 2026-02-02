import 'package:finance_app/core/constants/debt_constants.dart';
import 'package:finance_app/core/enums/category_type.dart';
import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';
import 'package:finance_app/domain/repositories/category_repository.dart';
import 'package:finance_app/domain/repositories/transaction_repository.dart';
import 'package:finance_app/domain/repositories/wallet_repository.dart';

class CreateDebtTransactionUseCase {
  final TransactionRepository _transactionRepository;
  final CategoryRepository _categoryRepository;
  final WalletRepository _walletRepository;

  CreateDebtTransactionUseCase({
    required TransactionRepository transactionRepository,
    required CategoryRepository categoryRepository,
    required WalletRepository walletRepository,
  }) : _transactionRepository = transactionRepository,
       _categoryRepository = categoryRepository,
       _walletRepository = walletRepository;

  Future<void> execute({
    required int debtId,
    required int amount,
    required TransactionType type,
    required String categoryName,
    required String note,
    required DateTime date,
  }) async {
    final walletId = await _ensureWalletExists();
    final categoryId = await _ensureCategoryExists(categoryName, type);

    final transaction = TransactionEntity(
      id: 0,
      amount: amount,
      type: type,
      categoryId: categoryId,
      walletId: walletId,
      date: date,
      note: note,
      debtId: debtId,
    );

    await _transactionRepository.addTransaction(transaction);
    await _updateWalletBalance(walletId, amount, type);
  }

  Future<int> _ensureWalletExists() async {
    final wallets = await _walletRepository.getWallets();
    if (wallets.isNotEmpty) {
      return wallets.first.id;
    }
    final newWallet = WalletEntity(
      id: 0,
      name: DebtConstants.defaultWalletName,
      balance: 0,
      icon: DebtConstants.defaultWalletIcon,
      createdAt: DateTime.now(),
    );
    await _walletRepository.addWallet(newWallet);
    final updatedWallets = await _walletRepository.getWallets();
    return updatedWallets.first.id;
  }

  Future<int> _ensureCategoryExists(
    String categoryName,
    TransactionType type,
  ) async {
    final categories = await _categoryRepository.getCategories();
    final targetCategoryType = type == TransactionType.income
        ? CategoryType.income
        : CategoryType.expense;

    try {
      final category = categories.firstWhere(
        (c) =>
            c.name.toLowerCase() == categoryName.toLowerCase() &&
            c.type == targetCategoryType,
      );
      return category.id;
    } catch (_) {
      final newCat = CategoryEntity(
        id: 0,
        name: categoryName,
        type: targetCategoryType,
        isSystem: true,
      );
      await _categoryRepository.addCategory(newCat);
      final updatedCats = await _categoryRepository.getCategories();
      return updatedCats
          .firstWhere(
            (c) =>
                c.name.toLowerCase() == categoryName.toLowerCase() &&
                c.type == targetCategoryType,
          )
          .id;
    }
  }

  Future<void> _updateWalletBalance(
    int walletId,
    int amount,
    TransactionType type,
  ) async {
    final wallet = await _walletRepository.getWalletById(walletId);
    if (wallet != null) {
      final amountChange = type == TransactionType.income ? amount : -amount;
      final updatedWallet = wallet.copyWith(
        balance: wallet.balance + amountChange,
      );
      await _walletRepository.updateWallet(updatedWallet);
    }
  }
}
