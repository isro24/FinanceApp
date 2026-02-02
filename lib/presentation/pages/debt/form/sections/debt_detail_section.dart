import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/widgets/shared/form_section.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DebtDetailSection extends StatelessWidget {
  final DateTime? dueDate;
  final VoidCallback onPickDate;
  final bool isPaid;
  final ValueChanged<bool> onPaidChanged;
  final bool showPaidSwitch;
  final Color cardColor;

  const DebtDetailSection({
    super.key,
    required this.dueDate,
    required this.onPickDate,
    required this.isPaid,
    required this.onPaidChanged,
    this.showPaidSwitch = false,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    return FormSection(
      title: 'Lainnya',
      children: [
        _buildFieldCard(
          context,
          cardColor,
          child: Column(
            children: [
              _buildDatePickerTile(context),
              if (showPaidSwitch) ...[_buildDivider(), _buildLunasSwitch()],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFieldCard(
    BuildContext context,
    Color color, {
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow(context),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      indent: 52,
      color: AppColors.divider.withAlpha(25),
    );
  }

  Widget _buildDatePickerTile(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.darkFab : AppColors.lightPrimary;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: primaryColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withAlpha(102),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(
          Icons.calendar_today_rounded,
          size: 18,
          color: AppColors.white,
        ),
      ),
      title: const Text(
        'Jatuh Tempo (Opsional)',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        dueDate == null
            ? 'Pilih tanggal'
            : DateFormat('dd MMMM yyyy').format(dueDate!),
        style: TextStyle(
          color: dueDate == null ? AppColors.divider : primaryColor,
          fontSize: 13,
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onPickDate,
    );
  }

  Widget _buildLunasSwitch() {
    return SwitchListTile(
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.income,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: AppColors.income.withAlpha(102),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(
          Icons.check_circle_outline_rounded,
          size: 18,
          color: AppColors.white,
        ),
      ),
      title: const Text(
        'Sudah Lunas?',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: const Text(
        'Tanda transaksi selesai',
        style: TextStyle(fontSize: 12),
      ),
      value: isPaid,
      onChanged: onPaidChanged,
      activeColor: AppColors.income,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}
