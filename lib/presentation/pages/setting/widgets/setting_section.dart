import 'package:finance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class SettingSection extends StatelessWidget {
  final String title;

  const SettingSection({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
          color: AppColors.divider.withAlpha(204),
        ),
      ),
    );
  }
}
