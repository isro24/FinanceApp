import 'package:finance_app/core/enums/category_type.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/pages/category/sections/category_form_section.dart';
import 'package:finance_app/presentation/widgets/shared/primary_button.dart';
import 'package:flutter/material.dart';

class CategoryFormDialog extends StatelessWidget {
  final String title;
  final CategoryType categoryType;
  final String? initialName;
  final Function(String name) onSave;

  const CategoryFormDialog({
    super.key,
    required this.title,
    required this.categoryType,
    this.initialName,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final nameController = TextEditingController(text: initialName);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final typeColor = categoryType == CategoryType.income
        ? AppColors.income
        : AppColors.expense;

    return AlertDialog(
      backgroundColor: isDark ? AppColors.darkCard : AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      actionsPadding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: typeColor.withAlpha(26),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              initialName == null
                  ? Icons.add_circle_outline_rounded
                  : Icons.edit_rounded,
              color: typeColor,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CategoryFormSection(nameController: nameController, isDark: isDark),
        ],
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Batal',
                  style: TextStyle(
                    color: AppColors.divider,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: PrimaryButton(
                text: 'Simpan',
                width: null,
                backgroundColor: typeColor,
                onPressed: () {
                  if (nameController.text.trim().isEmpty) return;
                  Navigator.pop(context);
                  onSave(nameController.text.trim());
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
