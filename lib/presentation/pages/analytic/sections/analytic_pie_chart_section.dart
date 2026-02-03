import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/presentation/widgets/shared/section_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

enum AnalyticSource { category, wallet }

class AnalyticPieChartSection extends StatefulWidget {
  final Map<String, double> categoryData;
  final Map<String, double> walletData;
  final double total;

  const AnalyticPieChartSection({
    super.key,
    required this.categoryData,
    required this.walletData,
    required this.total,
  });

  @override
  State<AnalyticPieChartSection> createState() =>
      _AnalyticPieChartSectionState();
}

class _AnalyticPieChartSectionState extends State<AnalyticPieChartSection> {
  int _touchedIndex = -1;
  AnalyticSource _source = AnalyticSource.category;

  @override
  Widget build(BuildContext context) {
    final data = _source == AnalyticSource.category
        ? widget.categoryData
        : widget.walletData;

    final entries = data.entries.toList();

    String centerLabel = 'Total';
    String centerAmount = formatShortCurrency(widget.total.toInt());
    Color centerColor = AppColors.divider;

    if (_touchedIndex != -1 && _touchedIndex < entries.length) {
      final entry = entries[_touchedIndex];
      centerLabel = entry.key;
      centerAmount = formatShortCurrency(entry.value.toInt());
      centerColor = _getColor(entry.key, entries.indexOf(entry));
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Analisis Pengeluaran',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.white : AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _source == AnalyticSource.category
                            ? 'Berdasarkan Kategori'
                            : 'Berdasarkan Dompet',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.divider,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.black.withAlpha(50)
                        : AppColors.lightGrey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _buildToggleButton(
                        icon: Icons.category_rounded,
                        label: 'Kategori',
                        isSelected: _source == AnalyticSource.category,
                        onTap: () => setState(() {
                          _source = AnalyticSource.category;
                          _touchedIndex = -1;
                        }),
                      ),
                      _buildToggleButton(
                        icon: Icons.account_balance_wallet_rounded,
                        label: 'Dompet',
                        isSelected: _source == AnalyticSource.wallet,
                        onTap: () => setState(() {
                          _source = AnalyticSource.wallet;
                          _touchedIndex = -1;
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (data.isEmpty)
            const SizedBox(
              height: 200,
              child: Center(child: Text('Belum ada data')),
            )
          else ...[
            SizedBox(
              height: 250,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      pieTouchData: PieTouchData(
                        touchCallback: (FlTouchEvent event, pieTouchResponse) {
                          setState(() {
                            if (!event.isInterestedForInteractions ||
                                pieTouchResponse == null ||
                                pieTouchResponse.touchedSection == null) {
                              if (event is FlTapUpEvent &&
                                  _touchedIndex != -1) {
                                _touchedIndex = -1;
                              }
                              return;
                            }
                            _touchedIndex = pieTouchResponse
                                .touchedSection!
                                .touchedSectionIndex;
                          });
                        },
                      ),
                      borderData: FlBorderData(show: false),
                      sectionsSpace: 2,
                      centerSpaceRadius: 60,
                      sections: List.generate(entries.length, (i) {
                        final isTouched = i == _touchedIndex;
                        final fontSize = isTouched ? 14.0 : 12.0;
                        final radius = isTouched ? 60.0 : 50.0;
                        final entry = entries[i];
                        final value = entry.value;
                        final percentage = (value / widget.total * 100);

                        return PieChartSectionData(
                          color: _getColor(entry.key, i),
                          value: value,
                          title: '${percentage.toStringAsFixed(0)}%',
                          radius: radius,
                          titleStyle: TextStyle(
                            fontSize: fontSize,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        );
                      }),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        centerLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.divider,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        centerAmount,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: centerColor == AppColors.divider
                              ? (isDark ? AppColors.white : AppColors.black)
                              : centerColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                children: entries.asMap().entries.map((entry) {
                  final index = entry.key;
                  final e = entry.value;
                  final percentage = (e.value / widget.total * 100);
                  final color = _getColor(e.key, index);
                  final isTouched = index == _touchedIndex;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (_touchedIndex == index) {
                          _touchedIndex = -1;
                        } else {
                          _touchedIndex = index;
                        }
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isTouched
                            ? color.withAlpha(25)
                            : AppColors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  e.key,
                                  style: TextStyle(
                                    fontWeight: isTouched
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text('${percentage.toStringAsFixed(1)}%'),
                              const SizedBox(width: 16),
                              Text(
                                formatCurrency(e.value),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          if (percentage > 0) ...[
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: percentage / 100,
                              backgroundColor: color.withAlpha(25),
                              valueColor: AlwaysStoppedAnimation<Color>(color),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildToggleButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppColors.white : AppColors.divider,
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getColor(String key, int index) {
    if (_source == AnalyticSource.category) {
      final List<Color> colors = [
        AppColors.expense,
        AppColors.warning,
        Colors.blue,
        Colors.purple,
        Colors.teal,
        Colors.brown,
        Colors.indigo,
      ];
      return colors[index % colors.length];
    } else {
      final List<Color> colors = [
        Colors.blueAccent,
        Colors.redAccent,
        Colors.green,
        Colors.orange,
        Colors.purpleAccent,
        Colors.cyan,
        Colors.indigoAccent,
        Colors.pink,
      ];
      return colors[index % colors.length];
    }
  }
}
