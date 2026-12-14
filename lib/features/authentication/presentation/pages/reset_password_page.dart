import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../application/login_form_notifier.dart';
import '../widgets/responsive_auth_layout.dart';

class ResetPasswordPage extends ConsumerStatefulWidget {
  final String initialEmail;

  const ResetPasswordPage({super.key, this.initialEmail = ''});

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  late final TextEditingController _emailController;
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _isPasswordObscured = true;
  String? _confirmError;

  @override
  void initState() {
    super.initState();
    final resolvedEmail = widget.initialEmail.isNotEmpty
        ? widget.initialEmail
        : ref.read(loginFormNotifierProvider).email;
    _emailController = TextEditingController(text: resolvedEmail);
    if (resolvedEmail.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(loginFormNotifierProvider.notifier).emailChanged(resolvedEmail);
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    setState(() => _confirmError = null);

    if (_newPasswordController.text != _confirmPasswordController.text) {
      setState(() => _confirmError = 'Passwords do not match');
      return;
    }

    final notifier = ref.read(loginFormNotifierProvider.notifier);
    notifier.emailChanged(_emailController.text.trim());

    final success = await notifier.resetPassword(
      otpCode: _otpController.text.trim(),
      newPassword: _newPasswordController.text,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password reset successfully. Sign in with your new password.',
          ),
          backgroundColor: AppColors.appleGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginFormNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return ResponsiveAuthLayout(
      appBarTitle: 'Verify OTP',
      showBackButton: true,
      onBack: () => context.go('/forgot-password'),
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
                  CupertinoIcons.shield_lefthalf_fill,
                  color: AppColors.brandRose,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Verify OTP &\nReset Password',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: titleColor,
                height: 1.15,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter the 6-digit code sent to your email and choose a strong new password.',
              style: TextStyle(fontSize: 15, color: subColor, height: 1.42),
            ),
            const SizedBox(height: 22),
            IosG2Card(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IosG2TextField(
                    label: 'Email',
                    hintText: 'owner@dormin.app',
                    prefixIcon: CupertinoIcons.mail,
                    controller: _emailController,
                    readOnly: widget.initialEmail.isNotEmpty,
                    onChanged: (val) => ref
                        .read(loginFormNotifierProvider.notifier)
                        .emailChanged(val),
                    errorText: state.emailError,
                  ),
                  const SizedBox(height: 14),
                  IosG2TextField(
                    label: '6-Digit Verification OTP',
                    hintText: '123456',
                    prefixIcon: CupertinoIcons.number,
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    onChanged: (val) => ref
                        .read(loginFormNotifierProvider.notifier)
                        .otpChanged(val),
                    errorText: state.otpError,
                  ),
                  const SizedBox(height: 14),
                  IosG2TextField(
                    label: 'New Password',
                    hintText: 'Minimum 8 characters',
                    prefixIcon: CupertinoIcons.lock,
                    obscureText: _isPasswordObscured,
                    controller: _newPasswordController,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordObscured
                            ? CupertinoIcons.eye
                            : CupertinoIcons.eye_slash,
                        color: subColor,
                        size: 19,
                      ),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        setState(
                          () => _isPasswordObscured = !_isPasswordObscured,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  IosG2TextField(
                    label: 'Confirm New Password',
                    hintText: 'Re-enter new password',
                    prefixIcon: CupertinoIcons.lock_shield,
                    obscureText: _isPasswordObscured,
                    controller: _confirmPasswordController,
                    errorText: _confirmError,
                  ),
                  if (state.errorMessage != null) ...[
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
                              state.errorMessage!,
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
                    label: 'Confirm Password Reset',
                    isLoading: state.isResettingPassword,
                    onPressed: _handleReset,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: IosG2Button(
                label: 'Resend OTP',
                variant: IosG2ButtonVariant.ghost,
                expand: false,
                height: 40,
                isLoading: state.isRequestingOtp,
                onPressed: () async {
                  final ok = await ref
                      .read(loginFormNotifierProvider.notifier)
                      .requestPasswordResetOtp();
                  if (ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'A fresh OTP has been sent to your email.',
                        ),
                        backgroundColor: AppColors.appleGreen,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
