import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';
import 'package:finance_app/presentation/pages/transaction/list/widgets/transaction_item_card.dart';
import 'package:finance_app/presentation/widgets/shared/empty_state_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionListSection extends StatelessWidget {
  final List<TransactionEntity> transactions;
  final Map<int, CategoryEntity> categoriesMap;
  final Map<int, WalletEntity> walletsMap;
  final ValueChanged<TransactionEntity> onTap;
  final ValueChanged<TransactionEntity> onEditTap;

  const TransactionListSection({
    super.key,
    required this.transactions,
    required this.categoriesMap,
    required this.walletsMap,
    required this.onTap,
    required this.onEditTap,
  });

  Map<String, List<TransactionEntity>> _groupTransactions(
    List<TransactionEntity> list,
  ) {
    final Map<String, List<TransactionEntity>> grouped = {};
    for (var tx in list) {
      final dateStr = DateFormat('dd MMMM yyyy', 'id_ID').format(tx.date);
      if (grouped[dateStr] == null) grouped[dateStr] = [];
      grouped[dateStr]!.add(tx);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;

    if (transactions.isEmpty) {
      return const EmptyStateWidget(
        message: 'Tidak ada transaksi',
        icon: Icons.history,
      );
    }

    final grouped = _groupTransactions(transactions);

    return Column(
      children: grouped.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                entry.key,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.divider,
                ),
              ),
            ),
            ...entry.value.map((t) {
              final category = categoriesMap[t.categoryId];
              return TransactionItemCard(
                transaction: t,
                category: category,
                cardColor: cardColor,
                showTime: true,
                onTap: () => onTap(t),
                onEditTap: () => onEditTap(t),
              );
            }),
          ],
        );
      }).toList(),
    );
  }
}
