import 'package:finance_app/core/constants/ui_constants.dart';
import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/presentation/widgets/shared/snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionItemCard extends StatelessWidget {
  final TransactionEntity transaction;
  final CategoryEntity? category;
  final Color cardColor;
  final VoidCallback? onTap;
  final VoidCallback? onEditTap;
  final bool showTime;

  const TransactionItemCard({
    super.key,
    required this.transaction,
    required this.category,
    required this.cardColor,
    this.onTap,
    this.onEditTap,
    this.showTime = false,
  });

  @override
  Widget build(BuildContext context) {
    final isTransfer = transaction.categoryId == 0;
    final isIncome = transaction.type == TransactionType.income;
    final iconColor = isTransfer
        ? AppColors.primary
        : (isIncome ? AppColors.income : AppColors.expense);
    final amountColor = isIncome ? AppColors.income : AppColors.expense;
    final sign = isIncome ? '+' : '-';
    final formattedAmount = formatCurrency(transaction.amount);

    final subText = showTime
        ? DateFormat('HH.mm').format(transaction.date)
        : DateFormat('dd MMM yyyy', 'id_ID').format(transaction.date);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow(context),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: iconColor.withAlpha(102),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                isTransfer
                    ? Icons.swap_horiz_rounded
                    : (isIncome ? Icons.trending_up : Icons.trending_down),
                color: AppColors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        isTransfer
                            ? (isIncome
                                  ? UiLabels.transferIn
                                  : UiLabels.transferOut)
                            : (category?.name ?? UiLabels.unknown),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  if (transaction.note != null &&
                      transaction.note!.isNotEmpty &&
                      showTime)
                    Text(
                      transaction.note!,
                      style: TextStyle(color: AppColors.divider, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  Text(
                    subText,
                    style: TextStyle(color: AppColors.divider, fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$sign $formattedAmount',
                  style: TextStyle(
                    color: amountColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                if (transaction.note != null &&
                    transaction.note!.isNotEmpty &&
                    !showTime)
                  Text(
                    transaction.note!,
                    style: TextStyle(color: AppColors.divider, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
            if (showTime) ...[
              const SizedBox(width: 8),
              if (transaction.debtId != null && transaction.debtId! > 0)
                GestureDetector(
                  onTap: () {
                    SnackBarHelper.show(
                      context,
                      message:
                          'Transaksi ini dikelola otomatis. Silakan cek di menu Utang.',
                      isError: true,
                    );
                  },
                  child: Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: AppColors.divider.withAlpha(102),
                  ),
                )
              else
                InkWell(
                  onTap: onEditTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(102),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.edit_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
