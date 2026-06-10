// lib/widgets/common/custom_text_field.dart
import 'package:flutter/material.dart';

import 'package:pettah_pulse/constants/colors.dart';

class CustomTextField extends StatefulWidget {
  final String hintText;
  final String? labelText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final int? maxLines;
  final Function(String)? onChanged;
  final VoidCallback? onSuffixIconPressed;
  final bool enabled;
  final int? maxLength; // Add this parameter
  final TextInputAction? textInputAction;

  const CustomTextField({
    super.key,
    required this.hintText,
    this.labelText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.controller,
    this.maxLines,
    this.onChanged,
    this.onSuffixIconPressed,
    this.enabled = true,
    this.maxLength, // Add this
    this.textInputAction,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _isObscured = false;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.labelText != null) ...[
          Text(
            widget.labelText!,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: widget.controller,
          obscureText: _isObscured,
          keyboardType: widget.keyboardType,
          validator: widget.validator,
          maxLines: widget.maxLines ?? 1,
          enabled: widget.enabled,
          onChanged: widget.onChanged,
          maxLength: widget.maxLength, // Add this
          textInputAction: widget.textInputAction,
          style: TextStyle(
            color: widget.enabled ? AppColors.textPrimary : AppColors.textHint,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: TextStyle(
              color: widget.enabled ? AppColors.textHint : AppColors.textHint.withValues(alpha: 0.5),
              fontSize: 14,
            ),
            prefixIcon: widget.prefixIcon != null
                ? Icon(
                    widget.prefixIcon,
                    color: widget.enabled ? AppColors.primary : AppColors.textHint,
                    size: 20,
                  )
                : null,
            suffixIcon: widget.suffixIcon != null
                ? IconButton(
                    icon: Icon(
                      _isObscured ? Icons.visibility : Icons.visibility_off,
                      color: widget.enabled ? AppColors.textHint : AppColors.textHint.withValues(alpha: 0.5),
                      size: 20,
                    ),
                    onPressed: widget.enabled ? (widget.onSuffixIconPressed ?? _toggleObscure) : null,
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: widget.enabled ? AppColors.borderColor : AppColors.borderColor.withValues(alpha: 0.5),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: widget.enabled ? AppColors.borderColor : AppColors.borderColor.withValues(alpha: 0.5),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: widget.enabled ? AppColors.primary : AppColors.borderColor,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.error),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            filled: !widget.enabled,
            fillColor: widget.enabled ? Colors.transparent : Colors.grey.shade100,
            counterText: widget.maxLength != null ? '' : null, // Hide counter if we're using maxLength
          ),
        ),
      ],
    );
  }

  void _toggleObscure() {
    setState(() {
      _isObscured = !_isObscured;
    });
  }
}