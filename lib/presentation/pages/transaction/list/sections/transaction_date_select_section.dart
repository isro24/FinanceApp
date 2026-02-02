import 'package:finance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionDateSelectSection extends StatelessWidget {
  final DateTime? selectedDate;
  final DateTime? selectedMonth;
  final Function(int) onMonthChanged;
  final VoidCallback onDateTap;

  const TransactionDateSelectSection({
    super.key,
    this.selectedDate,
    this.selectedMonth,
    required this.onMonthChanged,
    required this.onDateTap,
  });

  @override
  Widget build(BuildContext context) {
    String displayDate;
    if (selectedDate != null) {
      displayDate = DateFormat(
        'EEEE, d MMMM yyyy',
        'id_ID',
      ).format(selectedDate!);
    } else {
      displayDate = DateFormat(
        'MMMM yyyy',
        'id_ID',
      ).format(selectedMonth ?? DateTime.now());
    }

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
            Row(
              children: [
                if (selectedDate != null)
                  IconButton(
                    onPressed: () {
                      onMonthChanged(-1);
                    },
                    icon: const Icon(Icons.chevron_left),
                    color: AppColors.primary,
                  )
                else
                  IconButton(
                    onPressed: () => onMonthChanged(-1),
                    icon: const Icon(Icons.chevron_left),
                    color: AppColors.primary,
                  ),
              ],
            ),
            Expanded(
              child: InkWell(
                onTap: onDateTap,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8.0,
                    horizontal: 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        displayDate,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              children: [
                if (selectedDate != null)
                  IconButton(
                    onPressed: () => onMonthChanged(
                      1,
                    ),
                    icon: const Icon(Icons.chevron_right),
                    color: AppColors.primary,
                  )
                else
                  IconButton(
                    onPressed: () => onMonthChanged(1),
                    icon: const Icon(Icons.chevron_right),
                    color: AppColors.primary,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
