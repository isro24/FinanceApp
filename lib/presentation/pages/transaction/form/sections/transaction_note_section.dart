import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/widgets/shared/custom_text_field.dart';

import 'package:flutter/material.dart';

class TransactionNoteSection extends StatelessWidget {
  final TextEditingController noteController;
  final Color cardColor;

  const TransactionNoteSection({
    super.key,
    required this.noteController,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CustomTextField(
      controller: noteController,
      label: 'Catatan (Opsional)',
      hint: 'Tambahkan catatan transaksi...',
      icon: Icons.edit_note_rounded,
      maxLines: 3,
      fillColor: isDark ? AppColors.shadow(context) : Colors.white,
    );
  }
}
