import 'package:finance_app/domain/usecases/outputs/analytic_stats_output.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/presentation/widgets/shared/section_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AnalyticBudgetSection extends StatelessWidget {
  final List<BudgetVsSpending> data;
  final double totalBudget;
  final double totalSpent;
  final DateTime selectedMonth;
  final Function(DateTime) onMonthChanged;

  const AnalyticBudgetSection({
    super.key,
    required this.data,
    required this.totalBudget,
    required this.totalSpent,
    required this.selectedMonth,
    required this.onMonthChanged,
  });

  @override
  Widget build(BuildContext context) {
    final monthYearStr = DateFormat('MMMM yyyy', 'id_ID').format(selectedMonth);
    final now = DateTime.now();
    final isCurrentMonth =
        selectedMonth.year == now.year && selectedMonth.month == now.month;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              const Text(
                'Anggaran vs Pengeluaran',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () {
                    onMonthChanged(
                      DateTime(selectedMonth.year, selectedMonth.month - 1),
                    );
                  },
                  icon: const Icon(Icons.chevron_left),
                  color: AppColors.primary,
                  iconSize: 24,
                ),
                Text(
                  monthYearStr,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                IconButton(
                  onPressed: isCurrentMonth
                      ? null
                      : () {
                          onMonthChanged(
                            DateTime(
                              selectedMonth.year,
                              selectedMonth.month + 1,
                            ),
                          );
                        },
                  icon: const Icon(Icons.chevron_right),
                  color: isCurrentMonth ? AppColors.divider : AppColors.primary,
                  iconSize: 24,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (data.isEmpty)
            const SizedBox(
              height: 200,
              child: Center(
                child: Text(
                  'Belum ada anggaran yang ditetapkan',
                  style: TextStyle(color: AppColors.divider),
                ),
              ),
            )
          else ...[
            _buildSummary(),
            const SizedBox(height: 20),
            _buildChart(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem('Anggaran', AppColors.primary),
                const SizedBox(width: 24),
                _buildLegendItem('Pengeluaran', AppColors.expense),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final percentage = totalBudget > 0
        ? (totalSpent / totalBudget * 100).clamp(0.0, 100.0)
        : 0.0;
    final isOverBudget = totalSpent > totalBudget;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isOverBudget
            ? AppColors.expense.withAlpha(25)
            : AppColors.income.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isOverBudget
                  ? AppColors.expense.withAlpha(51)
                  : AppColors.income.withAlpha(51),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isOverBudget ? Icons.warning_rounded : Icons.check_circle,
              color: isOverBudget ? AppColors.expense : AppColors.income,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOverBudget ? 'Melebihi Anggaran!' : 'Dalam Batas Anggaran',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isOverBudget ? AppColors.expense : AppColors.income,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatCurrency(totalSpent.toInt())} / ${formatCurrency(totalBudget.toInt())}',
                  style: TextStyle(fontSize: 12, color: AppColors.divider),
                ),
              ],
            ),
          ),
          Text(
            '${percentage.toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isOverBudget ? AppColors.expense : AppColors.income,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart() {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: _getMaxY(),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final item = data[group.x];
                final label = rodIndex == 0 ? 'Anggaran' : 'Pengeluaran';
                final value = rodIndex == 0 ? item.budget : item.spent;
                return BarTooltipItem(
                  '$label\n${formatCurrency(value.toInt())}',
                  const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < data.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        _truncateName(data[index].categoryName),
                        style: TextStyle(
                          color: AppColors.divider,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 45,
                getTitlesWidget: (value, meta) {
                  return Text(
                    formatShortCurrency(value.toInt()),
                    style: TextStyle(fontSize: 10, color: AppColors.divider),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: _getMaxY() / 4,
            getDrawingHorizontalLine: (value) => FlLine(
              color: AppColors.divider.withAlpha(51),
              strokeWidth: 1,
              dashArray: [5, 5],
            ),
          ),
          barGroups: _buildBarGroups(),
        ),
      ),
    );
  }

  double _getMaxY() {
    double max = 0;
    for (var item in data) {
      if (item.budget > max) max = item.budget;
      if (item.spent > max) max = item.spent;
    }
    return max > 0 ? max * 1.2 : 100;
  }

  String _truncateName(String name) {
    if (name.length > 8) {
      return '${name.substring(0, 6)}..';
    }
    return name;
  }

  List<BarChartGroupData> _buildBarGroups() {
    return data.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: item.budget,
            color: AppColors.primary,
            width: 12,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
          ),
          BarChartRodData(
            toY: item.spent,
            color: item.isOverBudget ? AppColors.expense : AppColors.income,
            width: 12,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
          ),
        ],
      );
    }).toList();
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
