import 'package:aplikasi_tokped/core/app_colors.dart';
import 'package:flutter/material.dart';

// widget text field biar ga nulis decoration ulang terus
class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final bool? isPassword;
  final TextInputType? type;
  final Widget? suffix;
  final int maxLines;
  final TextInputAction? action;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.icon,
    this.isPassword,
    this.type,
    this.suffix,
    this.maxLines = 1,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final obscure = isPassword ?? false;

    return TextField(
      controller: controller,
      keyboardType: type,
      textInputAction: action,
      obscureText: obscure,
      // field password harus 1 baris
      maxLines: obscure ? 1 : maxLines,
      minLines: 1,
      style: const TextStyle(fontSize: 14.5, color: AppColors.darkPine),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14, color: AppColors.mutedText),
        filled: true,
        fillColor: AppColors.paleMint,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        prefixIcon: icon != null
            ? Icon(icon, color: AppColors.deepGreen, size: 20)
            : null,
        suffixIcon: suffix,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primaryGreen,
            width: 1.6,
          ),
        ),
      ),
    );
  }
}