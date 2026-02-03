import 'package:finance_app/core/enums/category_type.dart';
import 'package:finance_app/core/constants/ui_constants.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:flutter/material.dart';

class CategoryItemCard extends StatelessWidget {
  final CategoryEntity category;
  final Color color;
  final Color cardColor;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onLockTap;

  const CategoryItemCard({
    super.key,
    required this.category,
    required this.color,
    required this.cardColor,
    this.onEdit,
    this.onDelete,
    this.onLockTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider.withAlpha(20), width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withAlpha(10),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.category_rounded,
              color: AppColors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  category.type == CategoryType.income
                      ? UiLabels.categoryIncome
                      : UiLabels.categoryExpense,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.divider.withAlpha(180),
                  ),
                ),
              ],
            ),
          ),

          if (onEdit == null) ...[
            Material(
              color: AppColors.transparent,
              child: InkWell(
                onTap: onLockTap,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.divider.withAlpha(20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.divider,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
          if (onEdit != null) ...[
            const SizedBox(width: 8),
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
          ],
          if (onDelete != null) ...[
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
        ],
      ),
    );
  }
}
