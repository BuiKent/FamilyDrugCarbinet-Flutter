import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';

/// Standardized Glass-style TextField
/// 
/// Features:
/// - Proper rounded borders that work on focus
/// - Vertically centered text
/// - Theme-aware colors
/// - Consistent styling across app
class GlassTextField extends StatelessWidget {
  const GlassTextField({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.autofillHints,
    this.textInputAction,
    this.focusNode,
    this.onSubmitted,
    this.onChanged,
    this.errorText,
    this.maxLines = 1,
    this.minLines,
    this.enabled = true,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final List<String>? autofillHints;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final int maxLines;
  final int? minLines;
  final bool enabled;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasError = errorText != null;
    
    // Theme-aware colors
    final textColor = isDark ? textWhite : lightTextPrimary;
    final hintColor = isDark ? textGray : lightTextSecondary;
    final fillColor = isDark 
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white.withValues(alpha: 0.7);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.15)
        : lightGlassBorder;
    final focusBorderColor = isDark ? electricCyan : lightElectricCyan;
    final errorColor = Theme.of(context).colorScheme.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          focusNode: focusNode,
          autofillHints: autofillHints,
          textInputAction: textInputAction,
          onSubmitted: onSubmitted,
          onChanged: onChanged,
          enabled: enabled,
          readOnly: readOnly,
          maxLines: maxLines,
          minLines: minLines,
          textAlignVertical: TextAlignVertical.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: textColor),
          cursorColor: focusBorderColor,
          decoration: InputDecoration(
            hintText: hint ?? label,
            hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: hintColor,
            ),
            labelText: label != null && hint != null ? label : null,
            labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: hintColor,
            ),
            floatingLabelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: focusBorderColor,
            ),
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: fillColor,
            // Proper borders with rounded corners
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              borderSide: BorderSide(color: borderColor, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              borderSide: BorderSide(color: borderColor, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              borderSide: BorderSide(color: focusBorderColor, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              borderSide: BorderSide(color: errorColor, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              borderSide: BorderSide(color: errorColor, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              borderSide: BorderSide(color: borderColor.withValues(alpha: 0.5), width: 1),
            ),
            // Material Design 3 standard padding (56dp height for single line)
            // Multiline gets 16dp vertical padding
            contentPadding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg, // 16dp
              vertical: AppSpacing.lg,   // 16dp - gives ~56dp total height
            ),
            // Don't use isDense - it makes fields too flat
          ),
        ),
        // Error text below field
        if (hasError) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.lg),
            child: Text(
              errorText!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: errorColor,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
