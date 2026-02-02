import 'package:finance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class CategoryFormSection extends StatelessWidget {
  final TextEditingController nameController;
  final bool isDark;

  const CategoryFormSection({
    super.key,
    required this.nameController,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nama Kategori',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: nameController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Masukkan nama...',
            hintStyle: TextStyle(color: AppColors.divider),
            filled: true,
            fillColor: isDark
                ? AppColors.darkBackground
                : AppColors.lightBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}
