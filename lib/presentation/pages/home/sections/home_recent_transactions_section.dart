import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/presentation/pages/transaction/list/widgets/transaction_item_card.dart';
import 'package:flutter/material.dart';

class HomeRecentTransactionsSection extends StatelessWidget {
  final List<TransactionEntity> transactions;
  final Map<int, CategoryEntity> categoriesMap;
  final Color cardColor;

  final VoidCallback onSeeMore;

  const HomeRecentTransactionsSection({
    super.key,
    required this.transactions,
    required this.categoriesMap,
    required this.cardColor,
    required this.onSeeMore,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Transaksi Terkini',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: onSeeMore,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                backgroundColor: isDark
                    ? AppColors.white
                    : AppColors.divider.withAlpha(30),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Selengkapnya',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.black : AppColors.black87,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: isDark ? AppColors.black : AppColors.black87,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (transactions.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'Belum ada transaksi',
                style: TextStyle(color: AppColors.divider),
              ),
            ),
          )
        else
          ...transactions.map(
            (t) => TransactionItemCard(
              transaction: t,
              category: categoriesMap[t.categoryId],
              cardColor: cardColor,
            ),
          ),
      ],
    );
  }
}
