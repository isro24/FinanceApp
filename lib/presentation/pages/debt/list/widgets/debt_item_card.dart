import 'package:finance_app/core/constants/ui_constants.dart';
import 'package:finance_app/core/enums/debt_type.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/domain/entities/debt_entity.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DebtItemCard extends StatelessWidget {
  final DebtEntity debt;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onEdit;

  const DebtItemCard({
    super.key,
    required this.debt,
    this.onTap,
    this.onDoubleTap,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : AppColors.white;

    final isDebt = debt.type == DebtType.debt;
    final color = isDebt ? AppColors.expense : AppColors.income;
    final statusColor = debt.isPaid ? AppColors.income : AppColors.warning;
    final statusText = debt.isPaid ? UiLabels.paid : UiLabels.unpaid;

    final sign = isDebt ? '-' : '+';

    return GestureDetector(
      onTap: onTap,
      onDoubleTap: onDoubleTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: debt.isPaid
                ? AppColors.income.withAlpha(51)
                : AppColors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: color.withAlpha(102),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                isDebt ? Icons.person_outline : Icons.person_add_alt_1_outlined,
                color: AppColors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    debt.personName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    debt.title,
                    style: TextStyle(color: AppColors.divider, fontSize: 13),
                  ),
                  if (debt.dueDate != null)
                    Text(
                      'Tempo: ${DateFormat('dd MMM yyyy', 'id_ID').format(debt.dueDate!)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.divider,
                      ),
                    ),
                ],
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$sign ${formatCurrency(debt.amount)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(26),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Material(
              color: AppColors.transparent,
              child: InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    color: AppColors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
