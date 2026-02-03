import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/presentation/widgets/shared/section_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class AnalyticWalletSection extends StatefulWidget {
  final Map<String, double> data;
  final double total;

  const AnalyticWalletSection({
    super.key,
    required this.data,
    required this.total,
  });

  @override
  State<AnalyticWalletSection> createState() => _AnalyticWalletSectionState();
}

class _AnalyticWalletSectionState extends State<AnalyticWalletSection> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty || widget.total == 0) {
      return const SizedBox.shrink();
    }

    final entries = widget.data.entries.toList();

    final List<Color> colors = [
      AppColors.primary,
      AppColors.expense,
      AppColors.warning,
      Colors.indigo,
      Colors.purple,
      Colors.teal,
      Colors.brown,
      Colors.pink,
    ];

    String centerLabel = 'Total';
    String centerAmount = formatShortCurrency(widget.total.toInt());
    Color centerColor = AppColors.divider;

    if (_touchedIndex != -1 && _touchedIndex < entries.length) {
      final entry = entries[_touchedIndex];
      centerLabel = entry.key;
      centerAmount = formatShortCurrency(entry.value.toInt());
      centerColor = _getColor(entry.key, entries.indexOf(entry), colors);
    }

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(24),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Pengeluaran per Dompet',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 24),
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
                            if (event is FlTapUpEvent && _touchedIndex != -1) {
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
                        color: _getColor(entry.key, i, colors),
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
                            ? Theme.of(context).textTheme.bodyLarge?.color
                            : centerColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ...entries.asMap().entries.map((entry) {
            final index = entry.key;
            final e = entry.value;
            final percentage = (e.value / widget.total * 100);
            final color = _getColor(e.key, index, colors);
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
                          style: const TextStyle(fontWeight: FontWeight.bold),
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
          }),
        ],
      ),
    );
  }

  Color _getColor(String key, int index, List<Color> colors) {
    return colors[index % colors.length];
  }
}
