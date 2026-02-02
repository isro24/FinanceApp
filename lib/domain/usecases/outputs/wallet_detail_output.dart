import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';

class WalletDetailOutput {
  final WalletEntity wallet;
  final List<TransactionEntity> transactions;
  final List<CategoryEntity> categories;
  final double totalIncome;
  final double totalExpense;

  WalletDetailOutput({
    required this.wallet,
    required this.transactions,
    required this.categories,
    required this.totalIncome,
    required this.totalExpense,
  });
}
