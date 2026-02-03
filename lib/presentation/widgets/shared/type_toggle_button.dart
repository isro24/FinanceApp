import 'package:finance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class TypeToggleButton extends StatelessWidget {
  final String selectedType;
  final List<TypeOption> options;
  final ValueChanged<String> onChanged;
  final bool enabled;

  const TypeToggleButton({
    super.key,
    required this.selectedType,
    required this.options,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Opacity(
      opacity: enabled ? 1.0 : 0.6,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightGrey,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: options.map((option) {
            final isSelected = selectedType == option.value;

            return Expanded(
              child: GestureDetector(
                onTap: enabled ? () => onChanged(option.value) : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: isSelected ? option.color : AppColors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: option.color.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      option.label,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.white
                            : AppColors.inactiveText,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class TypeOption {
  final String label;
  final String value;
  final Color color;

  const TypeOption({
    required this.label,
    required this.value,
    required this.color,
  });
}
