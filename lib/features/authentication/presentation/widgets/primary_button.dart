import 'package:flutter/material.dart';
import '../../../../core/design_system/components/buttons/app_button.dart';

/// Legacy PrimaryButton adapter delegating styling to AppButton.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: icon,
      width: double.infinity,
      height: 54,
    );
  }
}
