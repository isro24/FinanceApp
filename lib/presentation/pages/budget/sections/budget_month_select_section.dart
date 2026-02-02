import 'package:finance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BudgetMonthSelectSection extends StatelessWidget {
  final DateTime selectedDate;
  final Function(int) onMonthChanged;

  const BudgetMonthSelectSection({
    super.key,
    required this.selectedDate,
    required this.onMonthChanged,
  });

  @override
  Widget build(BuildContext context) {
    final monthStr = DateFormat('MMMM yyyy', 'id_ID').format(selectedDate);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.primary.withAlpha(25),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: () => onMonthChanged(-1),
              icon: const Icon(Icons.chevron_left),
              color: AppColors.primary,
            ),
            Text(
              monthStr,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            IconButton(
              onPressed: () => onMonthChanged(1),
              icon: const Icon(Icons.chevron_right),
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
