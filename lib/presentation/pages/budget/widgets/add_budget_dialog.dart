import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/domain/entities/budget_entity.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/presentation/pages/budget/sections/budget_form_section.dart';
import 'package:finance_app/presentation/widgets/shared/primary_button.dart';
import 'package:flutter/material.dart';

class AddBudgetDialog extends StatefulWidget {
  final BudgetEntity? budget;
  final List<CategoryEntity> categories;
  final Set<int> existingCategoryIds;

  const AddBudgetDialog({
    super.key,
    this.budget,
    required this.categories,
    required this.existingCategoryIds,
  });

  @override
  State<AddBudgetDialog> createState() => _AddBudgetDialogState();
}

class _AddBudgetDialogState extends State<AddBudgetDialog> {
  late TextEditingController _amountController;
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.budget != null ? widget.budget!.amount.toString() : '',
    );
    _selectedCategoryId = widget.budget?.categoryId;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final availableCategories = widget.categories.where((c) {
      if (widget.budget != null && c.id == widget.budget!.categoryId) {
        return true;
      }
      return !widget.existingCategoryIds.contains(c.id);
    }).toList();

    return AlertDialog(
      backgroundColor: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      actionsPadding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.lightPrimary.withAlpha(26),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              widget.budget == null
                  ? Icons.add_circle_outline_rounded
                  : Icons.edit_rounded,
              color: AppColors.lightPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            widget.budget == null ? 'Buat Anggaran' : 'Edit Anggaran',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
        ],
      ),
      content: BudgetFormSection(
        budget: widget.budget,
        availableCategories: availableCategories,
        selectedCategoryId: _selectedCategoryId,
        onCategoryChanged: (val) => setState(() => _selectedCategoryId = val),
        amountController: _amountController,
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
                    color: Theme.of(context).dividerColor,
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
                onPressed: () {
                  if (_amountController.text.isEmpty ||
                      (widget.budget == null && _selectedCategoryId == null)) {
                    return;
                  }

                  final amount =
                      int.tryParse(
                        _amountController.text.replaceAll('.', ''),
                      ) ??
                      0;
                  if (amount <= 0) return;

                  final catId =
                      widget.budget?.categoryId ?? _selectedCategoryId!;

                  Navigator.pop(context, {
                    'amount': amount,
                    'categoryId': catId,
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
