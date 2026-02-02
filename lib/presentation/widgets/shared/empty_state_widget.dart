import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  final String message;
  final IconData icon;
  final double iconSize;
  final Color? color;

  const EmptyStateWidget({
    super.key,
    required this.message,
    required this.icon,
    this.iconSize = 64,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor =
        color ?? Theme.of(context).dividerColor.withValues(alpha: 0.5);
    final textStyle = TextStyle(color: Theme.of(context).dividerColor);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Icon(icon, size: iconSize, color: effectiveColor),
          const SizedBox(height: 16),
          Text(message, style: textStyle, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
