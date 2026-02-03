import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/presentation/widgets/shared/summary_stat_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HomeStatisticsSection extends StatelessWidget {
  final int transactionCount;
  final int avgExpense;
  final TransactionEntity? maxExpenseTransaction;
  final String? maxExpenseCategoryName;
  final Color cardColor;

  const HomeStatisticsSection({
    super.key,
    required this.transactionCount,
    required this.avgExpense,
    required this.maxExpenseTransaction,
    this.maxExpenseCategoryName,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monthYear = DateFormat('MMMM yyyy', 'id_ID').format(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Statistik Bulan Ini',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  size: 16,
                  color: AppColors.divider,
                ),
                const SizedBox(width: 6),
                Text(
                  monthYear,
                  style: TextStyle(
                    color: AppColors.divider,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: SummaryStatCard(
                label: 'Transaksi',
                value: '$transactionCount',
                unit: 'Kali',
                icon: Icons.receipt_long_rounded,
                color: AppColors.primary,
                cardColor: cardColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SummaryStatCard(
                label: 'Rata-rata',
                value: formatShortCurrency(avgExpense),
                icon: Icons.analytics_rounded,
                color: AppColors.warning,
                cardColor: cardColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        _buildLongStatCard(
          context: context,
          label: 'Pengeluaran Terbesar',
          value: formatCurrency(maxExpenseTransaction?.amount ?? 0),
          icon: Icons.expand_circle_down_rounded,
          color: AppColors.expense,
        ),
      ],
    );
  }

  Widget _buildLongStatCard({
    required BuildContext context,
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.transparent,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow(context),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: maxExpenseTransaction == null
              ? null
              : () async {
                  await Future.delayed(const Duration(milliseconds: 150));
                  if (context.mounted) {
                    _showMaxExpenseDetail(context);
                  }
                },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: color.withAlpha(102),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: AppColors.white, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: AppColors.divider,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        value,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.divider.withAlpha(77),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showMaxExpenseDetail(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => MaxExpenseDialog(
        transaction: maxExpenseTransaction!,
        categoryName: maxExpenseCategoryName,
      ),
    );
  }
}

class MaxExpenseDialog extends StatelessWidget {
  final TransactionEntity transaction;
  final String? categoryName;

  const MaxExpenseDialog({
    super.key,
    required this.transaction,
    this.categoryName,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat(
      'dd MMMM yyyy',
      'id_ID',
    ).format(transaction.date);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      backgroundColor: isDark ? AppColors.darkCard : AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: EdgeInsets.zero,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.expense.withAlpha(26),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.expense,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.expense.withAlpha(102),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.trending_down_rounded,
                    color: AppColors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    'Pengeluaran\nTerbesar',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Kategori', categoryName ?? 'Tanpa Kategori'),
                const SizedBox(height: 16),
                _buildDetailRow(
                  'Nominal',
                  formatCurrency(transaction.amount),
                  isAmount: true,
                ),
                const SizedBox(height: 16),
                _buildDetailRow('Tanggal', dateStr),
                if (transaction.note != null &&
                    transaction.note!.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Divider(height: 1),
                  const SizedBox(height: 20),
                  const Text(
                    'Catatan',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.divider,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    transaction.note!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppColors.divider.withAlpha(50)),
            ),
          ),
          child: Text(
            'Tutup',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.white : AppColors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isAmount = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.divider,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: isAmount ? 20 : 15,
            fontWeight: isAmount ? FontWeight.w800 : FontWeight.w600,
            color: isAmount ? AppColors.expense : null,
          ),
        ),
      ],
    );
  }
}
