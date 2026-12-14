import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../application/auth_notifier.dart';
import '../../application/auth_state.dart';
import '../widgets/responsive_auth_layout.dart';

/// Real session lock screen (`/lock`) presented when an authenticated session
/// is locked after background/foreground inactivity (`SEC-11`).
///
/// * Hardware back button is blocked (`PopScope(canPop: false)`).
/// * Supports Biometric unlock (rotating the refresh token via
///   `authenticateBiometricSession`) or Password re-verification for the locked
///   account, plus explicit Sign Out (full credential/cache/queue purge).
class SessionLockPage extends ConsumerStatefulWidget {
  const SessionLockPage({super.key});

  @override
  ConsumerState<SessionLockPage> createState() => _SessionLockPageState();
}

class _SessionLockPageState extends ConsumerState<SessionLockPage> {
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _showPasswordUnlock = false;
  String? _inlineError;

  @override
  void dispose() {
    _passwordController.clear();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _unlockWithBiometrics() async {
    HapticFeedback.lightImpact();
    setState(() => _inlineError = null);
    await ref
        .read(authNotifierProvider.notifier)
        .authenticateBiometricSession();
  }

  Future<void> _unlockWithPassword(String email) async {
    final pwd = _passwordController.text;
    if (email.trim().isEmpty) {
      setState(
        () => _inlineError =
            'Account email unavailable. Please sign out and sign in again.',
      );
      return;
    }
    if (pwd.isEmpty) {
      setState(() => _inlineError = 'Enter your password to unlock.');
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _inlineError = null);
    await ref
        .read(authNotifierProvider.notifier)
        .login(email: email.trim(), password: pwd);
    if (mounted) {
      _passwordController.clear();
    }
  }

  Future<void> _signOut() async {
    HapticFeedback.mediumImpact();
    _passwordController.clear();
    await ref.read(authNotifierProvider.notifier).logout();
    if (mounted) {
      context.go('/login');
    }
  }

  String _maskEmail(String email) {
    final trimmed = email.trim();
    final at = trimmed.indexOf('@');
    if (at <= 1) return trimmed;
    final visible = trimmed.substring(0, at > 2 ? 2 : 1);
    return '$visible***${trimmed.substring(at)}';
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final isBusy = authState.status == AuthStatus.loading;
    final lockedName = authState.user.fullName.trim();
    final lockedEmail = authState.user.email.trim();
    final hasFaceId = authState.availableBiometrics.any(
      (b) => b.name.toLowerCase().contains('face'),
    );

    final errorMessage = _inlineError ?? authState.failure?.message;

    return PopScope(
      canPop: false,
      child: ResponsiveAuthLayout(
        showBackButton: false,
        showTopAmbientGradient: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: AppShapes.decoration(
                    color: isDark
                        ? AppColors.brandRoseSoftDark
                        : AppColors.brandRoseSoftLight,
                    radius: 16,
                  ),
                  child: const Icon(
                    CupertinoIcons.lock_shield_fill,
                    color: AppColors.brandRose,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Session Locked',
                key: const Key('session_lock_title'),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                  letterSpacing: -0.6,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                lockedName.isNotEmpty
                    ? 'Your DormIn session for $lockedName was locked after inactivity.'
                    : 'Your DormIn session was locked after inactivity to protect tenant data.',
                style: TextStyle(fontSize: 15, color: subColor, height: 1.42),
              ),
              if (lockedEmail.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  _maskEmail(lockedEmail),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: subColor,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              IosG2Card(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (authState.isBiometricEnabled) ...[
                      IosG2Button(
                        key: const Key('session_lock_biometric_button'),
                        label: hasFaceId
                            ? 'Unlock with Face ID'
                            : 'Unlock with Biometrics',
                        leadingIcon: hasFaceId
                            ? CupertinoIcons.person_crop_circle
                            : CupertinoIcons.lock_open_fill,
                        isLoading: isBusy && !_showPasswordUnlock,
                        onPressed: isBusy ? null : _unlockWithBiometrics,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (!_showPasswordUnlock && lockedEmail.isNotEmpty)
                      IosG2Button(
                        key: const Key('session_lock_show_password_button'),
                        label: 'Unlock with Password',
                        variant: authState.isBiometricEnabled
                            ? IosG2ButtonVariant.secondary
                            : IosG2ButtonVariant.primary,
                        leadingIcon: CupertinoIcons.lock,
                        onPressed: isBusy
                            ? null
                            : () => setState(() => _showPasswordUnlock = true),
                      ),
                    if (_showPasswordUnlock && lockedEmail.isNotEmpty) ...[
                      IosG2TextField(
                        key: const Key('session_lock_password_field'),
                        label: 'Password',
                        hintText: 'Enter account password',
                        prefixIcon: CupertinoIcons.lock,
                        obscureText: _obscurePassword,
                        maxLength: 128,
                        controller: _passwordController,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? CupertinoIcons.eye
                                : CupertinoIcons.eye_slash,
                            color: subColor,
                            size: 19,
                          ),
                          onPressed: () {
                            setState(
                              () => _obscurePassword = !_obscurePassword,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      IosG2Button(
                        key: const Key('session_lock_password_submit_button'),
                        label: 'Verify & Unlock',
                        leadingIcon: CupertinoIcons.checkmark_shield_fill,
                        isLoading: isBusy,
                        onPressed: isBusy
                            ? null
                            : () => _unlockWithPassword(lockedEmail),
                      ),
                    ],
                    if (errorMessage != null && errorMessage.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: AppShapes.decoration(
                          color: AppColors.appleRed.withValues(
                            alpha: isDark ? 0.16 : 0.08,
                          ),
                          radius: AppShapes.chipRadius,
                          borderColor: AppColors.appleRed.withValues(
                            alpha: 0.35,
                          ),
                        ),
                        child: Text(
                          errorMessage,
                          style: const TextStyle(
                            color: AppColors.appleRed,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: IosG2Button(
                  key: const Key('session_lock_signout_button'),
                  label: 'Sign Out & Switch Account',
                  variant: IosG2ButtonVariant.ghost,
                  expand: false,
                  height: 40,
                  onPressed: isBusy ? null : _signOut,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
