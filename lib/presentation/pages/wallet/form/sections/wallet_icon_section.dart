import 'dart:io';
import 'package:finance_app/core/constants/wallet_brands.dart';
import 'package:finance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class WalletIconSection extends StatelessWidget {
  final String? selectedIcon;
  final ValueChanged<String> onIconSelected;
  final ValueChanged<WalletBrand> onBrandSelected;
  final VoidCallback onPickImage;

  const WalletIconSection({
    super.key,
    required this.selectedIcon,
    required this.onIconSelected,
    required this.onBrandSelected,
    required this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Pilih Ikon / Logo',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            TextButton.icon(
              onPressed: onPickImage,
              icon: const Icon(Icons.image),
              label: const Text('Upload Gambar'),
            ),
          ],
        ),
        if (selectedIcon != null &&
            !selectedIcon!.startsWith('assets/') &&
            int.tryParse(selectedIcon!) == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(selectedIcon!),
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Gambar Terpilih',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: WalletBrand.brands.map((brand) {
            return _buildBrandOption(context, brand);
          }).toList(),
        ),
        const SizedBox(height: 20),
        const Text(
          'Atau Icon Standar',
          style: TextStyle(fontSize: 14, color: AppColors.divider),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            Icons.account_balance_wallet_rounded,
            Icons.savings_rounded,
            Icons.payments_rounded,
            Icons.credit_card_rounded,
            Icons.account_balance_rounded,
            Icons.store_rounded,
            Icons.attach_money_rounded,
            Icons.shopping_bag_rounded,
          ].map((icon) => _buildIconOption(icon)).toList(),
        ),
      ],
    );
  }

  Widget _buildBrandOption(BuildContext context, WalletBrand brand) {
    bool isSelected = false;
    if (brand.imageAsset != null && selectedIcon == brand.imageAsset) {
      isSelected = true;
    }

    return GestureDetector(
      onTap: () => onBrandSelected(brand),
      child: Container(
        width: 60,
        height: 60,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? brand.color.withAlpha(50)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? brand.color : AppColors.divider.withAlpha(50),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: brand.imageAsset != null
            ? Image.asset(
                brand.imageAsset!,
                errorBuilder: (_, __, ___) =>
                    Icon(brand.defaultIcon, color: brand.color),
              )
            : Icon(brand.defaultIcon, color: brand.color),
      ),
    );
  }

  Widget _buildIconOption(IconData icon) {
    final code = icon.codePoint.toString();
    final isSelected = selectedIcon == code;
    return GestureDetector(
      onTap: () => onIconSelected(code),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : AppColors.divider.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.transparent,
          ),
        ),
        child: Icon(
          icon,
          color: isSelected ? AppColors.white : AppColors.primary,
        ),
      ),
    );
  }
}
