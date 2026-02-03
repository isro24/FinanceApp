import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/presentation/widgets/shared/custom_text_field.dart';
import 'package:flutter/material.dart';

class WalletNameSection extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController balanceController;

  const WalletNameSection({
    super.key,
    required this.nameController,
    required this.balanceController,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? null : AppColors.white;
    final labelColor = isDark ? AppColors.white : AppColors.black;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          controller: nameController,
          label: 'Nama Dompet',
          hint: 'Misal: E-Wallet, Cash',
          fillColor: fillColor,
          labelColor: labelColor,
          validator: (value) =>
              value?.isEmpty ?? true ? 'Nama tidak boleh kosong' : null,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: balanceController,
          label: 'Saldo Awal',
          prefixText: 'Rp ',
          keyboardType: TextInputType.number,
          alwaysShowPrefix: true,
          fillColor: fillColor,
          labelColor: labelColor,
          inputFormatters: [ThousandsSeparatorFormatter()],
          validator: (value) =>
              value?.isEmpty ?? true ? 'Saldo tidak boleh kosong' : null,
        ),
      ],
    );
  }
}
