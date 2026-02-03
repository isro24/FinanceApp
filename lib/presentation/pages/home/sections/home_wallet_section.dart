import 'dart:io';
import 'package:finance_app/core/router/route_paths.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/core/utils/currency_formatter.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeWalletSection extends StatelessWidget {
  final List<WalletEntity> wallets;
  final bool showBalance;

  const HomeWalletSection({
    super.key,
    required this.wallets,
    required this.showBalance,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? null : AppColors.black;

    if (wallets.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'DAFTAR DOMPET',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: textColor,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: wallets.length,
            clipBehavior: Clip.none,
            itemBuilder: (context, index) {
              final wallet = wallets[index];
              return _buildWalletCard(context, wallet);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWalletCard(BuildContext context, WalletEntity wallet) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color displayColor = isDark ? AppColors.darkCard : AppColors.white;

    if (wallet.color != null) {
      final intColor = int.tryParse(wallet.color!);
      if (intColor != null) {
        displayColor = Color(intColor).withOpacity(0.15);
        if (isDark) {
          displayColor = Color(intColor).withOpacity(0.2);
        }
      }
    }

    return GestureDetector(
      onTap: () {
        context.push(RoutePaths.walletDetail, extra: wallet.id);
      },
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: displayColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider.withAlpha(20)),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withAlpha(5),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _buildIcon(wallet.icon),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    wallet.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Saldo',
                  style: TextStyle(fontSize: 10, color: AppColors.divider),
                ),
                Text(
                  showBalance
                      ? formatCurrency(wallet.balance.toDouble())
                      : '••••••',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: wallet.balance >= 0
                        ? AppColors.income
                        : AppColors.expense,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(String? iconString) {
    if (iconString == null) {
      return const Icon(
        Icons.account_balance_wallet_rounded,
        size: 20,
        color: AppColors.primary,
      );
    }

    final codePoint = int.tryParse(iconString);
    if (codePoint != null) {
      return Icon(
        IconData(codePoint, fontFamily: 'MaterialIcons'),
        size: 20,
        color: AppColors.primary,
      );
    }

    if (iconString.startsWith('assets/')) {
      return Image.asset(
        iconString,
        width: 20,
        height: 20,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 20),
      );
    }

    try {
      return Image.file(
        File(iconString),
        width: 20,
        height: 20,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 20),
      );
    } catch (_) {}

    return const Icon(
      Icons.account_balance_wallet_rounded,
      size: 20,
      color: AppColors.primary,
    );
  }
}
