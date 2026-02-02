import 'package:finance_app/presentation/widgets/shared/amount_input_field.dart';
import 'package:flutter/material.dart';

class DebtAmountSection extends StatelessWidget {
  final TextEditingController controller;
  final Color color;
  final Color cardColor;

  const DebtAmountSection({
    super.key,
    required this.controller,
    required this.color,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: AmountInputField(
        controller: controller,
        color: color,
        cardColor: cardColor,
      ),
    );
  }
}
