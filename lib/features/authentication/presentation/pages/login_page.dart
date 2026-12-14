import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/connectivity/connectivity_notifier.dart';
import '../../../../core/connectivity/connectivity_status.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../application/auth_notifier.dart';
import '../../application/auth_state.dart';
import '../../application/login_form_notifier.dart';
import '../../domain/entities/biometric_status.dart';
import '../widgets/responsive_auth_layout.dart';

/// Ultra-Premium Apple HIG Login Screen (Light #F2F2F7 / OLED Dark #000000).
/// Uses IosG2Card, IosG2TextField, IosG2Button, CupertinoIcons, and FaceID / Biometric unlock.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isHydratingPermissions = false;
  int _selectedRoleTab = 0; // 0: Owner, 1: Staff, 2: Occupant

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _hydratePermissionsAndNavigate(AuthState authState) async {
    if (_isHydratingPermissions) return;
    setState(() => _isHydratingPermissions = true);

    try {
      if (authState.user.propertyId > 0) {
        await ref
            .read(activePropertyIdProvider.notifier)
            .selectProperty(authState.user.propertyId);
      }

      final summary = await ref.refresh(permissionsProvider.future);
      if (summary != null && summary.accessibleProperties.isNotEmpty) {
        await ref
            .read(activePropertyIdProvider.notifier)
            .syncFromAccessibleProperties(summary.accessibleProperties);
      }
    } catch (_) {
      // Allow dashboard to render and handle permission retry gracefully
    } finally {
      if (mounted) {
        setState(() => _isHydratingPermissions = false);
        context.go('/dashboard');
      }
    }
  }

  Future<void> _handleBiometricUnlock(AuthState authState) async {
    HapticFeedback.lightImpact();
    final notifier = ref.read(authNotifierProvider.notifier);

    if (authState.status == AuthStatus.awaitingBiometric ||
        authState.status == AuthStatus.sessionLocked) {
      await notifier.authenticateBiometricSession();
      return;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkElevatedSurface
              : AppColors.lightTextPrimary,
          content: const Text(
            'Sign in with email & password once, then enable Biometric Lock in Settings.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final connectivityStatus = ref.watch(connectivityNotifierProvider);
    final formState = ref.watch(loginFormNotifierProvider);
    final formNotifier = ref.read(loginFormNotifierProvider.notifier);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final isOffline =
        connectivityStatus == ConnectivityStatus.offline ||
        connectivityStatus == ConnectivityStatus.limitedInternet ||
        authState.status == AuthStatus.waitingForInternet ||
        authState.isOffline;

    final isLoading =
        formState.isSubmitting ||
        authState.status == AuthStatus.loading ||
        _isHydratingPermissions;

    final hasInput =
        _emailController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty;
    final canSubmit = !isOffline && !isLoading && hasInput;

    final hasFaceId = authState.availableBiometrics.any(
      (b) => b.name.toLowerCase().contains('face'),
    );
    final showBiometricPill =
        authState.biometricAvailability == BiometricAvailability.available ||
        authState.isBiometricEnabled ||
        authState.status == AuthStatus.awaitingBiometric ||
        authState.status == AuthStatus.sessionLocked;

    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.status == AuthStatus.authenticated &&
          previous?.status != AuthStatus.authenticated) {
        _hydratePermissionsAndNavigate(next);
      } else if (next.status == AuthStatus.unauthenticated &&
          next.failure != null &&
          previous?.failure != next.failure) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.failure!.message),
            backgroundColor: AppColors.appleRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    return ResponsiveAuthLayout(
      showBackButton: false,
      showTopAmbientGradient: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // DormIn v2 Native Mobile App Brand Header
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppColors.brandRoseGradient,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brandRose.withValues(alpha: 0.28),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    CupertinoIcons.building_2_fill,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DormIn',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          height: 1.05,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Owner · Staff · Occupant App',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // DormIn v2 Segmented 3-Role Switcher (Owner | Staff | Occupant)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkElevatedSurface
                    : const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  for (final entry in const [
                    (0, 'Owner'),
                    (1, 'Staff'),
                    (2, 'Occupant'),
                  ])
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedRoleTab = entry.$1);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _selectedRoleTab == entry.$1
                                ? (isDark
                                      ? AppColors.darkSurface
                                      : Colors.white)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _selectedRoleTab == entry.$1
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: isDark ? 0.24 : 0.06,
                                      ),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : const [],
                          ),
                          child: Text(
                            entry.$2,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: _selectedRoleTab == entry.$1
                                  ? textPrimary
                                  : textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (isOffline) ...[
              IosG2Card(
                padding: const EdgeInsets.all(14),
                cornerRadius: AppShapes.inputRadius,
                backgroundColor: AppColors.appleRed.withValues(
                  alpha: isDark ? 0.16 : 0.08,
                ),
                borderColor: AppColors.appleRed.withValues(alpha: 0.35),
                child: Row(
                  children: [
                    const Icon(
                      CupertinoIcons.wifi_slash,
                      color: AppColors.appleRed,
                      size: 19,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'No internet connection. Sign in resumes automatically once online.',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            if (_selectedRoleTab == 2) ...[
              IosG2Card(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Occupant & Guest Stay',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Access your stay details, rent receipts, meal check-in, and maintenance requests with your property QR or booking code.',
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    IosG2Button(
                      label: 'Open Occupant Portal',
                      leadingIcon: CupertinoIcons.qrcode_viewfinder,
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        context.go('/occupant');
                      },
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Solid High-Contrast G2 Form Card (Owner / Staff Sign In)
              IosG2Card(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _selectedRoleTab == 1
                          ? 'Staff Sign In'
                          : 'Owner Sign In',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _selectedRoleTab == 1
                          ? 'Use the email and password assigned by your property owner.'
                          : 'Manage properties, rooms, bookings, and live collections.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    IosG2TextField(
                      label: 'Work Email',
                      hintText: _selectedRoleTab == 1
                          ? 'staff@dormin.app'
                          : 'owner@dormin.app',
                      prefixIcon: CupertinoIcons.mail,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      errorText: formState.emailError,
                      onChanged: (val) {
                        formNotifier.emailChanged(val);
                        setState(() {});
                      },
                    ),
                  const SizedBox(height: 16),
                  IosG2TextField(
                    label: 'Password',
                    hintText: 'Enter your password',
                    prefixIcon: CupertinoIcons.lock,
                    controller: _passwordController,
                    obscureText: !formState.isPasswordVisible,
                    textInputAction: TextInputAction.done,
                    errorText: formState.passwordError,
                    onChanged: (val) {
                      formNotifier.passwordChanged(val);
                      setState(() {});
                    },
                    suffixIcon: IconButton(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        formNotifier.togglePasswordVisibility();
                      },
                      icon: Icon(
                        formState.isPasswordVisible
                            ? CupertinoIcons.eye_slash
                            : CupertinoIcons.eye,
                        size: 19,
                        color: textSecondary,
                      ),
                      tooltip: formState.isPasswordVisible
                          ? 'Hide password'
                          : 'Show password',
                    ),
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 2,
                      ),
                      minimumSize: Size.zero,
                      onPressed: isOffline
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              context.go('/forgot-password');
                            },
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brandRose,
                        ),
                      ),
                    ),
                  ),

                  if (formState.errorMessage != null) ...[
                    const SizedBox(height: 4),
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
                          const SizedBox(width: 8),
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
                    const SizedBox(height: 14),
                  ] else
                    const SizedBox(height: 8),

                  IosG2Button(
                    label: _isHydratingPermissions
                        ? 'Preparing Workspace...'
                        : 'Sign In',
                    isLoading: isLoading,
                    onPressed: canSubmit ? formNotifier.submitLogin : null,
                  ),
                ],
              ),
            ),
            ],

            if (showBiometricPill) ...[
              const SizedBox(height: 18),
              Center(
                child: _BiometricUnlockPill(
                  icon: hasFaceId
                      ? CupertinoIcons.viewfinder
                      : CupertinoIcons.lock_shield,
                  label: hasFaceId
                      ? 'Unlock with Face ID'
                      : 'Unlock with Biometrics',
                  isEnabled: !isOffline && !isLoading,
                  onTap: () => _handleBiometricUnlock(authState),
                ),
              ),
            ],

            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                HapticFeedback.selectionClick();
                context.go('/occupant');
              },
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                side: BorderSide(
                  color: isDark
                      ? AppColors.darkSeparator
                      : AppColors.lightGroupedSeparator,
                ),
              ),
              icon: const Icon(
                CupertinoIcons.bed_double_fill,
                size: 18,
                color: AppColors.brandRose,
              ),
              label: Text(
                'Continue as Occupant / Guest',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ),

            const SizedBox(height: 20),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.shield_lefthalf_fill,
                    size: 14,
                    color: textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Protected by encrypted JWT rotation & property RBAC',
                    style: TextStyle(
                      fontSize: 12,
                      color: textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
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

class _BiometricUnlockPill extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isEnabled;
  final VoidCallback onTap;

  const _BiometricUnlockPill({
    required this.icon,
    required this.label,
    required this.isEnabled,
    required this.onTap,
  });

  @override
  State<_BiometricUnlockPill> createState() => _BiometricUnlockPillState();
}

class _BiometricUnlockPillState extends State<_BiometricUnlockPill> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark
        ? AppColors.darkSeparator
        : AppColors.lightGroupedSeparator;
    final fg = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return AnimatedScale(
      scale: _pressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: Opacity(
        opacity: widget.isEnabled ? 1.0 : 0.45,
        child: DecoratedBox(
          decoration: AppShapes.decoration(
            color: bg,
            radius: AppShapes.tileRadius,
            borderColor: border,
          ),
          child: Material(
            type: MaterialType.transparency,
            shape: AppShapes.tile(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: AppShapes.tile(),
              onHighlightChanged: (v) {
                if (widget.isEnabled) setState(() => _pressed = v);
              },
              onTap: widget.isEnabled ? widget.onTap : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(widget.icon, size: 19, color: AppColors.brandRose),
                    const SizedBox(width: 9),
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
