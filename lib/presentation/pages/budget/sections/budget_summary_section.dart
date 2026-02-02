import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:flutter/material.dart';

class BudgetSummarySection extends StatelessWidget {
  final int totalBudget;
  final int totalSpent;

  const BudgetSummarySection({
    super.key,
    required this.totalBudget,
    required this.totalSpent,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradientStart = isDark
        ? AppColors.darkCardGradientStart
        : AppColors.lightCardGradientStart;
    final gradientEnd = isDark
        ? AppColors.darkCardGradientEnd
        : AppColors.lightCardGradientEnd;

    double totalProgress = totalBudget > 0
        ? (totalSpent / totalBudget).clamp(0.0, 1.0)
        : 0.0;
    String percentText = (totalProgress * 100).toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [gradientStart, gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientStart.withAlpha(isDark ? 51 : 77),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.white.withAlpha(51),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.track_changes,
                  color: AppColors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Anggaran Bulan Ini',
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Total Pengeluaran',
                style: TextStyle(color: AppColors.white70, fontSize: 13),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatCurrency(totalSpent),
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'dari ${formatCurrency(totalBudget)}',
                    style: TextStyle(
                      color: AppColors.white.withAlpha(153),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: totalProgress,
              backgroundColor: AppColors.white.withAlpha(51),
              valueColor: const AlwaysStoppedAnimation(AppColors.income),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$percentText% terpakai',
            style: const TextStyle(color: AppColors.white, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: AppColors.white70,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                totalProgress >= 1.0
                    ? 'Anggaran telah terlampaui!'
                    : 'Anggaran terkendali dengan baik',
                style: const TextStyle(color: AppColors.white70, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
