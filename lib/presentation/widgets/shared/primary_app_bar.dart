import 'package:finance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PrimaryAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? customTitle;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final bool automaticallyImplyLeading;
  final PreferredSizeWidget? bottom;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const PrimaryAppBar({
    super.key,
    required this.title,
    this.customTitle,
    this.actions,
    this.leading,
    this.centerTitle = true,
    this.automaticallyImplyLeading = true,
    this.bottom,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        backgroundColor ?? (isDark ? AppColors.darkCard : AppColors.primary);
    final fgColor = foregroundColor ?? AppColors.white;

    return AppBar(
      title:
          customTitle ??
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: fgColor,
              fontSize: 18,
            ),
          ),
      centerTitle: centerTitle,
      actions: actions,
      bottom: bottom,
      backgroundColor: bgColor,
      foregroundColor: fgColor,
      iconTheme: IconThemeData(color: fgColor),
      actionsIconTheme: IconThemeData(color: fgColor),
      scrolledUnderElevation: 0,
      surfaceTintColor: AppColors.transparent,
      leading:
          leading ??
          (automaticallyImplyLeading && context.canPop()
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.pop(),
                )
              : null),
      automaticallyImplyLeading: automaticallyImplyLeading,
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0.0));
}
