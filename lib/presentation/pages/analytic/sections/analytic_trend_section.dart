import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/widgets/shared/section_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AnalyticTrendSection extends StatelessWidget {
  final List<double> incomeData;
  final List<double> expenseData;
  final List<DateTime> dates;

  const AnalyticTrendSection({
    super.key,
    required this.incomeData,
    required this.expenseData,
    required this.dates,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              const Text(
                'Trend 7 Hari Terakhir',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (incomeData.isEmpty || expenseData.isEmpty)
            const SizedBox(
              height: 200,
              child: Center(child: Text('Belum ada data')),
            )
          else ...[
            _buildChart(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.income,
                  ),
                ),
                const SizedBox(width: 4),
                const Text('Pemasukan', style: TextStyle(fontSize: 12)),
                const SizedBox(width: 16),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.expense,
                  ),
                ),
                const SizedBox(width: 4),
                const Text('Pengeluaran', style: TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChart() {
    double maxY = 0;
    for (var d in incomeData) {
      if (d > maxY) maxY = d;
    }
    for (var d in expenseData) {
      if (d > maxY) maxY = d;
    }
    if (maxY == 0) maxY = 100;

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: maxY / 4,
            getDrawingHorizontalLine: (value) => FlLine(
              color: AppColors.divider.withAlpha(51),
              strokeWidth: 1,
              dashArray: [5, 5],
            ),
            getDrawingVerticalLine: (value) =>
                FlLine(color: AppColors.divider.withAlpha(51), strokeWidth: 1),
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
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < dates.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        DateFormat('d MMM', 'id_ID').format(dates[index]),
                        style: TextStyle(
                          color: AppColors.divider,
                          fontSize: 10,
                        ),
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
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  if (value == 0) {
                    return const Text('0', style: TextStyle(fontSize: 10));
                  }
                  if (value >= 1000) {
                    return Text(
                      '${(value / 1000).toStringAsFixed(0)}k',
                      style: TextStyle(fontSize: 10, color: AppColors.divider),
                    );
                  }
                  return Text(
                    value.toStringAsFixed(0),
                    style: TextStyle(color: AppColors.divider, fontSize: 10),
                  );
                },
                interval: maxY / 4,
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (dates.length - 1).toDouble(),
          minY: 0,
          maxY: maxY * 1.1,
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(incomeData.length, (i) {
                return FlSpot(i.toDouble(), incomeData[i]);
              }),
              isCurved: true,
              color: AppColors.income,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.income.withAlpha(25),
              ),
            ),
            LineChartBarData(
              spots: List.generate(expenseData.length, (i) {
                return FlSpot(i.toDouble(), expenseData[i]);
              }),
              isCurved: true,
              color: AppColors.expense,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.expense.withAlpha(25),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
