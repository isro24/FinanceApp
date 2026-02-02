import 'package:finance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DatePickerTile extends StatelessWidget {
  final String label;
  final DateTime selectedDate;
  final Color cardColor;
  final VoidCallback onTap;

  const DatePickerTile({
    super.key,
    required this.label,
    required this.selectedDate,
    required this.cardColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkFab
                      : AppColors.lightPrimary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  DateFormat(
                    'EEEE, dd MMMM yyyy',
                    'id_ID',
                  ).format(selectedDate),
                  style: const TextStyle(fontSize: 15),
                ),
                const Spacer(),
                Icon(Icons.chevron_right, color: AppColors.divider),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
