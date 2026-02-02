import 'package:finance_app/core/theme/app_colors.dart';
import 'package:finance_app/presentation/widgets/shared/section_card.dart';
import 'package:flutter/material.dart';

class AnalyticInsightSection extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const AnalyticInsightSection({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final infoColor = AppColors.primary;

    return SectionCard(
      color: infoColor.withAlpha(25),
      showShadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.warning, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(color: AppColors.divider, height: 1.4),
          ),
        ],
      ),
    );
  }
}
