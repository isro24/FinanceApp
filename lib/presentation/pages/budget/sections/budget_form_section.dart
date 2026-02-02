import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/domain/entities/budget_entity.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/presentation/widgets/shared/custom_dropdown_field.dart';
import 'package:finance_app/presentation/widgets/shared/custom_text_field.dart';
import 'package:flutter/material.dart';

class BudgetFormSection extends StatelessWidget {
  final BudgetEntity? budget;
  final List<CategoryEntity> availableCategories;
  final int? selectedCategoryId;
  final Function(int?) onCategoryChanged;
  final TextEditingController amountController;

  const BudgetFormSection({
    super.key,
    this.budget,
    required this.availableCategories,
    required this.selectedCategoryId,
    required this.onCategoryChanged,
    required this.amountController,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldFillColor = isDark ? AppColors.darkBackground : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (budget == null) ...[
          CustomDropdownField<int>(
            label: 'Kategori Pengeluaran',
            value: selectedCategoryId,
            items: availableCategories.map((c) {
              return DropdownMenuItem(value: c.id, child: Text(c.name));
            }).toList(),
            onChanged: onCategoryChanged,
            hint: 'Pilih Kategori',
            icon: Icons.grid_view_rounded,
            fillColor: fieldFillColor,
          ),
          const SizedBox(height: 20),
        ],
        CustomTextField(
          controller: amountController,
          label: 'Batas Anggaran',
          keyboardType: TextInputType.number,
          inputFormatters: [ThousandsSeparatorFormatter()],
          textStyle: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.lightPrimary,
          ),
          prefixText: 'Rp ',
          prefixStyle: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.lightPrimary,
          ),
          alwaysShowPrefix: true,
          fillColor: fieldFillColor,
        ),
      ],
    );
  }
}
