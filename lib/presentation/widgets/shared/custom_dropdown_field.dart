import 'package:finance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class CustomDropdownField<T> extends StatelessWidget {
  final String label;
  final String? hint;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final IconData? icon;
  final Color? fillColor;

  const CustomDropdownField({
    super.key,
    required this.label,
    required this.items,
    required this.onChanged,
    this.value,
    this.hint,
    this.icon,
    this.fillColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultFillColor = isDark
        ? AppColors.darkCard
        : AppColors.lightBackground;
    final dropdownColor = isDark ? AppColors.darkCard : AppColors.white;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.divider,
            ),
          ),
          const SizedBox(height: 8),
        ],
        DropdownButtonFormField<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          dropdownColor: dropdownColor,
          borderRadius: BorderRadius.circular(20),
          menuMaxHeight: 300,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: fillColor ?? defaultFillColor,
            hintText: hint,
            hintStyle: TextStyle(color: AppColors.divider.withAlpha(128)),
            prefixIcon: icon != null
                ? Icon(icon, color: AppColors.divider)
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }
}
