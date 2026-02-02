import 'package:finance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final TextInputType keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final String? prefixText;
  final TextStyle? prefixStyle;
  final TextStyle? textStyle;
  final VoidCallback? onTap;
  final bool readOnly;
  final Color? fillColor;
  final bool alwaysShowPrefix;
  final Color? labelColor;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.validator,
    this.inputFormatters,
    this.prefixText,
    this.prefixStyle,
    this.textStyle,
    this.onTap,
    this.readOnly = false,
    this.fillColor,
    this.alwaysShowPrefix = false,
    this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultFillColor = isDark
        ? AppColors.darkCard
        : AppColors.lightBackground;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: labelColor ?? AppColors.divider,
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          inputFormatters: inputFormatters,
          style: textStyle ?? const TextStyle(fontWeight: FontWeight.w500),
          onTap: onTap,
          readOnly: readOnly,
          decoration: InputDecoration(
            filled: true,
            fillColor: fillColor ?? defaultFillColor,
            hintText: hint,
            hintStyle: TextStyle(color: AppColors.divider.withAlpha(128)),
            prefixIcon: icon != null
                ? Icon(icon, color: AppColors.divider)
                : (alwaysShowPrefix && prefixText != null
                      ? Padding(
                          padding: const EdgeInsets.only(left: 16, right: 8),
                          child: Text(
                            prefixText!,
                            style:
                                prefixStyle ??
                                const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.divider,
                                ),
                          ),
                        )
                      : null),
            prefixIconConstraints: alwaysShowPrefix
                ? const BoxConstraints(minWidth: 0, minHeight: 0)
                : null,
            prefixText: alwaysShowPrefix ? null : prefixText,
            prefixStyle: prefixStyle,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            contentPadding: alwaysShowPrefix
                ? const EdgeInsets.only(top: 16, bottom: 16, right: 16)
                : const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }
}
