import 'package:finance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class FormSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final bool withCard;
  final Color? cardColor;
  final EdgeInsetsGeometry? padding;
  final bool hasShadow;

  const FormSection({
    super.key,
    required this.title,
    required this.children,
    this.withCard = false,
    this.cardColor,
    this.padding,
    this.hasShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: AppColors.divider.withAlpha(204),
              ),
            ),
          ),
        ],
        if (withCard)
          Container(
            padding: padding ?? const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor ?? Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: hasShadow
                  ? [
                      BoxShadow(
                        color: AppColors.shadow(context).withAlpha(51),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
      ],
    );
  }
}
