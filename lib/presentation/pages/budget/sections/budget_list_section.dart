import 'package:finance_app/core/enums/category_type.dart';
import 'package:finance_app/domain/entities/budget_entity.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/presentation/pages/budget/widgets/budget_item_card.dart';
import 'package:finance_app/presentation/widgets/shared/empty_state_widget.dart';
import 'package:flutter/material.dart';

class BudgetListSection extends StatelessWidget {
  final List<BudgetEntity> budgets;
  final List<CategoryEntity> categories;
  final Map<int, int> expenseByCategory;
  final Function(BudgetEntity) onEdit;
  final Function(int) onDelete;

  const BudgetListSection({
    super.key,
    required this.budgets,
    required this.categories,
    required this.expenseByCategory,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (budgets.isEmpty) {
      return const EmptyStateWidget(
        message: 'Belum ada anggaran bulan ini',
        icon: Icons.savings_outlined,
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: budgets.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final budget = budgets[index];
        final category = categories.cast<CategoryEntity>().firstWhere(
          (c) => c.id == budget.categoryId,
          orElse: () => CategoryEntity(
            id: 0,
            name: 'Unknown',
            type: CategoryType.expense,
          ),
        );
        final spent = expenseByCategory[budget.categoryId] ?? 0;

        return BudgetItemCard(
          budget: budget,
          category: category,
          spent: spent,
          onEdit: () => onEdit(budget),
          onDelete: () => onDelete(budget.id),
        );
      },
    );
  }
}
