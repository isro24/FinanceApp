import 'dart:io';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';
import 'package:flutter/material.dart';

class WalletItemCard extends StatelessWidget {
  final WalletEntity wallet;
  final Color cardColor;
  final VoidCallback onEdit;
  final VoidCallback? onTap;
  final bool showBalance;

  const WalletItemCard({
    super.key,
    required this.wallet,
    required this.cardColor,
    required this.onEdit,
    this.onTap,
    this.showBalance = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider.withAlpha(20)),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withAlpha(5),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _buildWalletIcon(wallet.icon),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    wallet.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatCurrency(wallet.balance.toDouble()),
                    style: TextStyle(
                      fontSize: 14,
                      color: wallet.balance >= 0
                          ? AppColors.income
                          : AppColors.expense,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Material(
              color: AppColors.transparent,
              child: InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.lightPrimary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    color: AppColors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletIcon(String? iconString) {
    if (iconString == null) {
      return const Icon(
        Icons.account_balance_wallet_rounded,
        color: AppColors.primary,
      );
    }

    final codePoint = int.tryParse(iconString);
    if (codePoint != null) {
      return Icon(
        IconData(codePoint, fontFamily: 'MaterialIcons'),
        color: AppColors.primary,
      );
    }

    if (iconString.startsWith('assets/')) {
      return Image.asset(
        iconString,
        width: 24,
        height: 24,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
      );
    }

    try {
      final file = File(iconString);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: 24,
          height: 24,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
        );
      }
    } catch (_) {}

    return const Icon(
      Icons.account_balance_wallet_rounded,
      color: AppColors.primary,
    );
  }
}
