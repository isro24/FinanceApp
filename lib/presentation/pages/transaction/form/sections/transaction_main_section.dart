import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/widgets/shared/amount_input_field.dart';
import 'package:flutter/material.dart';

class TransactionMainSection extends StatelessWidget {
  final TransactionType selectedType;
  final ValueChanged<TransactionType> onTypeChanged;
  final TextEditingController amountController;
  final Color cardColor;

  const TransactionMainSection({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
    required this.amountController,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    return AmountInputField(
      controller: amountController,
      color: selectedType == TransactionType.transfer
          ? AppColors.primary
          : (selectedType == TransactionType.income
                ? AppColors.income
                : AppColors.expense),
      cardColor: cardColor,
    );
  }
}
