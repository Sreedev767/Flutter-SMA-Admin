import 'package:flutter/material.dart';
import '../../../../core/design_system/components/inputs/app_text_field.dart';

/// Legacy AuthTextField adapter delegating styling to AppTextField.
class AuthTextField extends StatelessWidget {
  final String? label;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final bool readOnly;
  final Widget? suffixIcon;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final TextInputType keyboardType;

  const AuthTextField({
    super.key,
    this.label,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.readOnly = false,
    this.suffixIcon,
    this.errorText,
    this.onChanged,
    this.controller,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: label,
      hintText: hintText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      obscureText: obscureText,
      readOnly: readOnly,
      errorText: errorText,
      onChanged: onChanged,
      controller: controller,
      keyboardType: keyboardType,
    );
  }
}
