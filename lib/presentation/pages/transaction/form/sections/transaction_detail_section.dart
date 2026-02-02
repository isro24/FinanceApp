import 'package:finance_app/core/enums/transaction_type.dart';
import 'package:finance_app/core/router/route_paths.dart';
import 'package:finance_app/core/constants/ui_constants.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/domain/entities/wallet_entity.dart';
import 'package:finance_app/presentation/widgets/shared/custom_dropdown_field.dart';
import 'package:finance_app/presentation/widgets/shared/form_section.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';

class TransactionDetailSection extends StatelessWidget {
  final List<CategoryEntity> categories;
  final List<WalletEntity> wallets;
  final CategoryEntity? selectedCategory;
  final int? selectedWalletId;
  final int? targetWalletId;
  final ValueChanged<CategoryEntity?> onCategoryChanged;
  final ValueChanged<WalletEntity?> onWalletChanged;
  final ValueChanged<WalletEntity?>? onTargetWalletChanged;
  final VoidCallback onRefreshCategories;
  final String transactionType;
  final DateTime selectedDate;
  final VoidCallback onDateTap;
  final Color cardColor;
  final bool disableCategory;

  const TransactionDetailSection({
    super.key,
    required this.categories,
    required this.wallets,
    required this.selectedCategory,
    required this.selectedWalletId,
    this.targetWalletId,
    required this.onCategoryChanged,
    required this.onWalletChanged,
    this.onTargetWalletChanged,
    required this.onRefreshCategories,
    required this.transactionType,
    required this.selectedDate,
    required this.onDateTap,
    required this.cardColor,
    this.disableCategory = false,
  });

  @override
  Widget build(BuildContext context) {
    if (transactionType == TransactionType.transfer.value) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomDropdownField<WalletEntity>(
            label: 'Dompet Sumber',
            hint: 'Pilih Dompet',
            value:
                wallets.firstWhereOrNull((w) => w.id == selectedWalletId) ??
                wallets.firstWhereOrNull((w) => w.id == 1),
            items: wallets.map((wallet) {
              return DropdownMenuItem(
                value: wallet,
                child: _buildWalletItem(wallet),
              );
            }).toList(),
            onChanged: onWalletChanged,
            icon: Icons.account_balance_wallet_outlined,
            fillColor: cardColor,
          ),
          const SizedBox(height: 16),
          Center(
            child: Icon(Icons.arrow_downward_rounded, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          CustomDropdownField<WalletEntity>(
            label: 'Dompet Tujuan',
            hint: 'Pilih Tujuan',
            value: wallets.firstWhereOrNull((w) => w.id == targetWalletId),
            items: wallets.where((w) => w.id != selectedWalletId).map((wallet) {
              return DropdownMenuItem(
                value: wallet,
                child: _buildWalletItem(wallet),
              );
            }).toList(),
            onChanged: onTargetWalletChanged ?? (_) {},
            icon: Icons.account_balance_wallet_rounded,
            fillColor: cardColor,
          ),
          const SizedBox(height: 24),
          _buildDateSection(),
        ],
      );
    }

    final filteredCategories = categories
        .where((c) => c.type.value == transactionType)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (filteredCategories.isEmpty && !disableCategory)
          GestureDetector(
            onTap: () async {
              await context.push(RoutePaths.category);
              onRefreshCategories();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.expense.withAlpha(26),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.expense.withAlpha(128)),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: AppColors.expense),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Belum ada kategori. Ketuk untuk buat baru',
                      style: TextStyle(
                        color: AppColors.expense,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.expense,
                    size: 20,
                  ),
                ],
              ),
            ),
          )
        else if (disableCategory)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline, color: AppColors.divider),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tipe Transaksi',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.divider,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      selectedCategory?.name ?? UiLabels.transfer,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.divider,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          CustomDropdownField<CategoryEntity>(
            label: 'Kategori',
            hint: 'Pilih Kategori',
            value: selectedCategory,
            items: filteredCategories.map((category) {
              return DropdownMenuItem(
                value: category,
                child: Text(category.name),
              );
            }).toList(),
            onChanged: onCategoryChanged,
            icon: Icons.grid_view_rounded,
            fillColor: cardColor,
          ),
        const SizedBox(height: 16),
        CustomDropdownField<WalletEntity>(
          label: 'Pilih Dompet',
          hint: 'Dompet Utama',
          value:
              wallets.firstWhereOrNull((w) => w.id == selectedWalletId) ??
              wallets.firstWhereOrNull((w) => w.id == 1),
          items: wallets.map((wallet) {
            return DropdownMenuItem(
              value: wallet,
              child: _buildWalletItem(wallet),
            );
          }).toList(),
          onChanged: onWalletChanged,
          icon: Icons.wallet_rounded,
          fillColor: cardColor,
        ),
        const SizedBox(height: 24),
        _buildDateSection(),
      ],
    );
  }

  Widget _buildDateSection() {
    return FormSection(
      title: 'LAINNYA',
      withCard: true,
      cardColor: cardColor,
      padding: EdgeInsets.zero,
      hasShadow: false,
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(26),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.calendar_today_rounded,
              size: 18,
              color: AppColors.primary,
            ),
          ),
          title: const Text(
            'Tanggal',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            DateFormat('dd MMMM yyyy', 'id_ID').format(selectedDate),
            style: const TextStyle(fontSize: 13, color: AppColors.divider),
          ),
          trailing: const Icon(Icons.chevron_right_rounded, size: 20),
          onTap: onDateTap,
        ),
      ],
    );
  }

  Widget _buildWalletItem(WalletEntity wallet) {
    return Row(
      children: [
        if (wallet.icon != null && wallet.icon!.startsWith('assets/'))
          Image.asset(wallet.icon!, width: 18, height: 18)
        else
          Icon(
            wallet.icon != null && int.tryParse(wallet.icon!) != null
                ? IconData(int.parse(wallet.icon!), fontFamily: 'MaterialIcons')
                : Icons.account_balance_wallet_rounded,
            size: 18,
            color: AppColors.primary,
          ),
        const SizedBox(width: 8),
        Text(wallet.name),
      ],
    );
  }
}
