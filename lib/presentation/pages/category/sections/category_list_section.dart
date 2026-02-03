import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/domain/entities/category_entity.dart';
import 'package:finance_app/presentation/pages/category/widgets/category_item_card.dart';
import 'package:finance_app/presentation/widgets/shared/empty_state_widget.dart';
import 'package:finance_app/presentation/widgets/shared/snackbar_helper.dart';
import 'package:flutter/material.dart';

class CategoryListSection extends StatelessWidget {
  final String title;
  final List<CategoryEntity> categories;
  final IconData icon;
  final Color color;
  final Color cardColor;
  final Function(CategoryEntity) onEditPressed;
  final Function(CategoryEntity) onDeletePressed;

  const CategoryListSection({
    super.key,
    required this.title,
    required this.categories,
    required this.icon,
    required this.color,
    required this.cardColor,
    required this.onEditPressed,
    required this.onDeletePressed,
  });

  @override
  Widget build(BuildContext context) {
    final regularCategories = categories.where((c) => !c.isSystem).toList();
    final systemCategories = categories.where((c) => c.isSystem).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppColors.white, size: 18),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.divider,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.divider.withAlpha(15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${categories.length} Item',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.divider.withAlpha(180),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (categories.isEmpty)
          _buildEmptyState()
        else ...[
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: regularCategories.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return CategoryItemCard(
                category: regularCategories[index],
                color: color,
                cardColor: cardColor,
                onEdit: () => onEditPressed(regularCategories[index]),
                onDelete: () => onDeletePressed(regularCategories[index]),
              );
            },
          ),

          if (systemCategories.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                const Icon(
                  Icons.settings_suggest_rounded,
                  size: 16,
                  color: AppColors.divider,
                ),
                const SizedBox(width: 8),
                Text(
                  'Kategori Sistem',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.divider.withAlpha(180),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Divider(
                    color: AppColors.divider.withAlpha(50),
                    thickness: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.divider.withAlpha(10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 14,
                    color: AppColors.divider,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Kategori ini dibuat otomatis oleh sistem untuk kebutuhan fitur tertentu dan tidak dapat diubah.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.divider.withAlpha(200),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: systemCategories.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return CategoryItemCard(
                  category: systemCategories[index],
                  color: color.withAlpha(150),
                  cardColor: cardColor,
                  onEdit: null,
                  onDelete: null,
                  onLockTap: () {
                    SnackBarHelper.show(
                      context,
                      message:
                          'Kategori ini dikelola sistem & tidak bisa diedit.',
                      isError: true,
                    );
                  },
                );
              },
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.divider.withAlpha(20)),
      ),
      child: const EmptyStateWidget(
        message: 'Belum ada kategori',
        icon: Icons.category_outlined,
        iconSize: 56,
      ),
    );
  }
}
