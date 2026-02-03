import 'package:finance_app/core/constants/ui_constants.dart';
import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/widgets/shared/primary_button.dart';
import 'package:flutter/material.dart';

class TransactionFilterModal extends StatefulWidget {
  final String currentSort;
  final String currentFilterType;
  final bool showSummary;
  final bool showTransfers;
  final Function(
    String sortOption,
    String filterType,
    bool showSummary,
    bool showTransfers,
  )
  onApply;

  const TransactionFilterModal({
    super.key,
    required this.currentSort,
    required this.currentFilterType,
    required this.showSummary,
    required this.showTransfers,
    required this.onApply,
  });

  @override
  State<TransactionFilterModal> createState() => _TransactionFilterModalState();
}

class _TransactionFilterModalState extends State<TransactionFilterModal> {
  late String _selectedSort;
  late String _selectedFilterType;
  late bool _showSummary;
  late bool _showTransfers;

  @override
  void initState() {
    super.initState();
    _selectedSort = widget.currentSort;
    _selectedFilterType = widget.currentFilterType;
    _showSummary = widget.showSummary;
    _showTransfers = widget.showTransfers;
  }

  void _applyFilter() {
    widget.onApply(
      _selectedSort,
      _selectedFilterType,
      _showSummary,
      _showTransfers,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final modalColor = isDark ? AppColors.darkCard : AppColors.lightCard;

    return Container(
      decoration: BoxDecoration(
        color: modalColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider.withAlpha(77),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Urutkan & Filter',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          const Text(
            'Urutkan Berdasarkan',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 12),
          _buildRadioOption('Terbaru', 'date_desc'),
          _buildRadioOption('Terlama', 'date_asc'),
          _buildRadioOption('Nominal Terbesar', 'amount_desc'),
          _buildRadioOption('Nominal Terkecil', 'amount_asc'),

          const SizedBox(height: 24),

          const Text(
            'Tipe Transaksi',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTypeChip('Semua', 'all'),
                const SizedBox(width: 8),
                _buildTypeChip(
                  UiLabels.income,
                  TransactionType.income.value,
                  AppColors.income,
                ),
                const SizedBox(width: 8),
                _buildTypeChip(
                  UiLabels.expense,
                  TransactionType.expense.value,
                  AppColors.expense,
                ),
                const SizedBox(width: 8),
                _buildTypeChip(
                  UiLabels.transfer,
                  TransactionType.transfer.value,
                  AppColors.primary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tampilkan Ringkasan',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              Switch(
                value: _showSummary,
                onChanged: (val) => setState(() => _showSummary = val),
                activeColor: AppColors.primary,
              ),
            ],
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tampilkan Transfer',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              Switch(
                value: _showTransfers,
                onChanged: (val) => setState(() => _showTransfers = val),
                activeColor: AppColors.primary,
              ),
            ],
          ),

          const SizedBox(height: 24),

          PrimaryButton(text: 'Terapkan', onPressed: _applyFilter),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildTypeChip(String label, String value, [Color? color]) {
    final isSelected = _selectedFilterType == value;
    final chipColor = isSelected
        ? (color ?? AppColors.primary)
        : AppColors.divider.withAlpha(50);
    final textColor = isSelected
        ? AppColors.white
        : Theme.of(context).textTheme.bodyMedium?.color;

    return GestureDetector(
      onTap: () => setState(() => _selectedFilterType = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: chipColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildRadioOption(String label, String value) {
    final isSelected = _selectedSort == value;
    return InkWell(
      onTap: () => setState(() => _selectedSort = value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.primary : AppColors.divider,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
