import 'package:finance_app/core/constants/ui_constants.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/widgets/shared/primary_button.dart';
import 'package:flutter/material.dart';

class DebtFilterModal extends StatefulWidget {
  final String currentSort;
  final String currentFilterStatus;
  final String currentFilterType;
  final Function(String sortOption, String filterStatus, String filterType)
  onApply;

  const DebtFilterModal({
    super.key,
    required this.currentSort,
    required this.currentFilterStatus,
    required this.currentFilterType,
    required this.onApply,
  });

  @override
  State<DebtFilterModal> createState() => _DebtFilterModalState();
}

class _DebtFilterModalState extends State<DebtFilterModal> {
  late String _selectedSort;
  late String _selectedFilterStatus;
  late String _selectedFilterType;

  @override
  void initState() {
    super.initState();
    _selectedSort = widget.currentSort;
    _selectedFilterStatus = widget.currentFilterStatus;
    _selectedFilterType = widget.currentFilterType;
  }

  void _applyFilter() {
    widget.onApply(_selectedSort, _selectedFilterStatus, _selectedFilterType);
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
          _buildRadioOption('Terbaru', 'newest'),
          _buildRadioOption('Terlama', 'oldest'),
          _buildRadioOption('Utang Terbanyak', 'highest'),
          _buildRadioOption('Utang Paling Sedikit', 'lowest'),

          const SizedBox(height: 24),

          const Text(
            'Tipe',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTypeChip('Semua', 'all', null, isStatus: false),
                const SizedBox(width: 10),
                _buildTypeChip(
                  UiLabels.debt,
                  'debt',
                  AppColors.expense,
                  isStatus: false,
                ),
                const SizedBox(width: 10),
                _buildTypeChip(
                  UiLabels.credit,
                  'credit',
                  AppColors.income,
                  isStatus: false,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Status',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildTypeChip('Semua', 'all', null, isStatus: true),
              const SizedBox(width: 10),
              _buildTypeChip(
                UiLabels.paid,
                'paid',
                Colors.green,
                isStatus: true,
              ),
              const SizedBox(width: 10),
              _buildTypeChip(
                UiLabels.unpaid,
                'unpaid',
                Colors.red,
                isStatus: true,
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

  Widget _buildTypeChip(
    String label,
    String value,
    Color? color, {
    required bool isStatus,
  }) {
    final isSelected = isStatus
        ? _selectedFilterStatus == value
        : _selectedFilterType == value;
    final chipColor = isSelected
        ? (color ?? AppColors.primary)
        : AppColors.divider.withAlpha(50);
    final textColor = isSelected
        ? Colors.white
        : Theme.of(context).textTheme.bodyMedium?.color;

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isStatus) {
            _selectedFilterStatus = value;
          } else {
            _selectedFilterType = value;
          }
        });
      },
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
