import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/spa_colors.dart';
import '../theme/spa_typography.dart';

class SpaTextField extends StatelessWidget {
  const SpaTextField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.requiredField = false,
    this.obscureText = false,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.inputFormatters,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.onTap,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final bool requiredField;
  final bool obscureText;
  final bool readOnly;
  final int maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                label,
                style: SpaTypography.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (requiredField)
              Text(
                ' *',
                style: SpaTypography.label.copyWith(color: SpaColors.error),
              ),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          readOnly: readOnly,
          maxLines: maxLines,
          maxLength: maxLength,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          onChanged: onChanged,
          onTap: onTap,
          style: SpaTypography.body.copyWith(
            color: readOnly ? SpaColors.textSecondary : SpaColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            filled: true,
            fillColor:
                readOnly ? SpaColors.neutralBg : SpaColors.cardSurface,
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, size: 18, color: SpaColors.textSecondary)
                : null,
            suffixIcon: suffixIcon,
            counterStyle: SpaTypography.micro,
          ),
        ),
      ],
    );
  }
}
