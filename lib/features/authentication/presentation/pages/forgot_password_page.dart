import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../application/login_form_notifier.dart';
import '../widgets/responsive_auth_layout.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final TextEditingController _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final existingEmail = ref.read(loginFormNotifierProvider).email;
    if (existingEmail.isNotEmpty) {
      _emailController.text = existingEmail;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleRequestOtp() async {
    final email = _emailController.text.trim();
    final formNotifier = ref.read(loginFormNotifierProvider.notifier);
    formNotifier.emailChanged(email);

    final sent = await formNotifier.requestPasswordResetOtp();

    if (sent && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'A 6-digit verification OTP has been sent to your email.',
          ),
          backgroundColor: AppColors.appleGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go('/reset-password', extra: email);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(loginFormNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return ResponsiveAuthLayout(
      appBarTitle: 'Reset Password',
      showBackButton: true,
      onBack: () => context.go('/login'),
      showTopAmbientGradient: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 52,
                height: 52,
                decoration: AppShapes.decoration(
                  color: isDark
                      ? AppColors.brandRoseSoftDark
                      : AppColors.brandRoseSoftLight,
                  radius: 16,
                ),
                child: const Icon(
                  CupertinoIcons.lock_rotation,
                  color: AppColors.brandRose,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Forgot Password?',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: titleColor,
                height: 1.15,
                letterSpacing: -0.7,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter your registered email address and we will send a 6-digit verification OTP to securely reset your password.',
              style: TextStyle(fontSize: 15, color: subColor, height: 1.42),
            ),
            const SizedBox(height: 24),
            IosG2Card(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IosG2TextField(
                    label: 'Registered Email',
                    hintText: 'owner@dormin.app',
                    prefixIcon: CupertinoIcons.mail,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    errorText: formState.emailError,
                    onChanged: (v) => ref
                        .read(loginFormNotifierProvider.notifier)
                        .emailChanged(v),
                  ),
                  if (formState.errorMessage != null) ...[
                    const SizedBox(height: 14),
                    IosG2Card(
                      padding: const EdgeInsets.all(12),
                      cornerRadius: AppShapes.chipRadius,
                      backgroundColor: AppColors.appleRed.withValues(
                        alpha: isDark ? 0.16 : 0.08,
                      ),
                      borderColor: AppColors.appleRed.withValues(alpha: 0.35),
                      child: Row(
                        children: [
                          const Icon(
                            CupertinoIcons.exclamationmark_circle_fill,
                            color: AppColors.appleRed,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              formState.errorMessage!,
                              style: const TextStyle(
                                color: AppColors.appleRed,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  IosG2Button(
                    label: 'Send Verification OTP',
                    isLoading: formState.isRequestingOtp,
                    onPressed: _handleRequestOtp,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
