import 'package:finance_app/core/constants/ui_constants.dart';
import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/transaction_entity.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionDetailModal extends StatelessWidget {
  final TransactionEntity transaction;
  final CategoryEntity? category;
  final Map<int, WalletEntity> walletsMap;
  final String? counterpartWalletName;
  final VoidCallback onDelete;

  const TransactionDetailModal({
    super.key,
    required this.transaction,
    required this.category,
    required this.walletsMap,
    this.counterpartWalletName,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final isTransfer = transaction.categoryId == 0;

    final themeColor = isTransfer
        ? AppColors.primary
        : (isIncome ? AppColors.income : AppColors.expense);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateStr = DateFormat(
      'dd MMMM yyyy, HH:mm',
      'id_ID',
    ).format(transaction.date);

    final String myWalletName =
        walletsMap[transaction.walletId]?.name ?? 'Utama';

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
              color: themeColor.withAlpha(26),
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
                    color: themeColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: themeColor.withAlpha(102),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    isTransfer
                        ? Icons.swap_horiz_rounded
                        : (isIncome
                              ? Icons.trending_up_rounded
                              : Icons.trending_down_rounded),
                    color: AppColors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    isTransfer
                        ? (isIncome
                                  ? UiLabels.transferIn
                                  : UiLabels.transferOut)
                              .replaceAll(' ', '\n')
                        : (isIncome
                              ? 'Detail\nPemasukan'
                              : 'Detail\nPengeluaran'),
                    style: const TextStyle(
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
                if (isTransfer) ...[
                  const Text(
                    'Aliran Dana',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.divider,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(26),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.primary.withAlpha(50),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'DARI',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              Text(
                                isIncome
                                    ? (counterpartWalletName ?? '...')
                                    : myWalletName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'KE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              Text(
                                isIncome
                                    ? myWalletName
                                    : (counterpartWalletName ?? '...'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                _buildDetailRow(
                  'Kategori',
                  isTransfer
                      ? UiLabels.transfer
                      : (category?.name ?? 'Tanpa Kategori'),
                ),
                const SizedBox(height: 16),
                if (!isTransfer) ...[
                  _buildDetailRow('Dompet', myWalletName),
                  const SizedBox(height: 16),
                ],
                _buildDetailRow(
                  'Nominal',
                  formatCurrency(transaction.amount),
                  isAmount: true,
                  amountColor: themeColor,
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
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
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
            ),
            if (transaction.debtId == null || transaction.debtId == 0) ...[
              const SizedBox(width: 12),
              InkWell(
                onTap: onDelete,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.expense,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.expense.withAlpha(102),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool isAmount = false,
    Color? amountColor,
  }) {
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
            color: isAmount ? amountColor : null,
          ),
        ),
      ],
    );
  }
}
