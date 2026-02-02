import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:flutter/material.dart';

class HomeBalanceSection extends StatelessWidget {
  final int balance;
  final int income;
  final int expense;
  final bool showBalance;
  final VoidCallback onToggleVisibility;

  const HomeBalanceSection({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
    required this.showBalance,
    required this.onToggleVisibility,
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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [gradientStart, gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.white.withAlpha(51),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.account_balance_wallet,
                  color: AppColors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Total Saldo',
                  style: TextStyle(color: AppColors.white70, fontSize: 14),
                ),
              ),
              IconButton(
                onPressed: onToggleVisibility,
                icon: Icon(
                  showBalance ? Icons.visibility : Icons.visibility_off,
                  color: AppColors.white.withAlpha(179),
                  size: 20,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text(
            showBalance ? formatCurrency(balance) : '••••••',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          if (income > 0 || expense > 0)
            Row(
              children: [
                if (income > 0)
                  Expanded(
                    child: _buildSubCard(
                      icon: Icons.trending_up,
                      iconColor: AppColors.income,
                      label: 'Pemasukan',
                      amount: showBalance ? formatCurrency(income) : '••••••',
                    ),
                  ),
                if (income > 0 && expense > 0) const SizedBox(width: 12),
                if (expense > 0)
                  Expanded(
                    child: _buildSubCard(
                      icon: Icons.trending_down,
                      iconColor: AppColors.expense,
                      label: 'Pengeluaran',
                      amount: showBalance ? formatCurrency(expense) : '••••••',
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSubCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String amount,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white.withAlpha(38),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: AppColors.white.withAlpha(179),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            amount,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
