import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/domain/entities/budget_entity.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:flutter/material.dart';

class BudgetItemCard extends StatelessWidget {
  final BudgetEntity budget;
  final CategoryEntity category;
  final int spent;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const BudgetItemCard({
    super.key,
    required this.budget,
    required this.category,
    required this.spent,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;
    final progress = budget.amount > 0
        ? (spent / budget.amount).clamp(0.0, 1.0)
        : 0.0;
    final percent = (progress * 100).toStringAsFixed(1);
    final remaining = budget.amount - spent;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider.withAlpha(25)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow(context),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Text(
                    'Anggaran Bulanan',
                    style: TextStyle(color: AppColors.divider, fontSize: 12),
                  ),
                ],
              ),
              Row(
                children: [
                  Material(
                    color: AppColors.transparent,
                    child: InkWell(
                      onTap: onEdit,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.lightPrimary,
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
                  const SizedBox(width: 8),
                  Material(
                    color: AppColors.transparent,
                    child: InkWell(
                      onTap: onDelete,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.expense,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Terpakai',
                style: TextStyle(color: AppColors.divider, fontSize: 13),
              ),
              Text(
                formatCurrency(spent),
                style: const TextStyle(
                  color: AppColors.successText,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.divider.withAlpha(25),
              valueColor: AlwaysStoppedAnimation(
                progress >= 1.0
                    ? Theme.of(context).colorScheme.error
                    : AppColors.income,
              ),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$percent% dari ${formatCurrency(budget.amount)}',
                style: const TextStyle(color: AppColors.divider, fontSize: 11),
              ),
              Text(
                remaining >= 0
                    ? 'Sisa ${formatCurrency(remaining)}'
                    : 'Over ${formatCurrency(-remaining)}',
                style: TextStyle(
                  color: remaining >= 0
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.error,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
