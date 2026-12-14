import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../authentication/domain/entities/biometric_status.dart';
import '../../application/settings_notifier.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsState = ref.watch(settingsNotifierProvider);
    final settingsNotifier = ref.read(settingsNotifierProvider.notifier);
    final authState = ref.watch(authNotifierProvider);
    final authNotifier = ref.read(authNotifierProvider.notifier);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final textColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final dividerColor = isDark
        ? AppColors.darkSeparator
        : AppColors.lightGroupedSeparator;

    final bool biometricSupported =
        authState.biometricAvailability != BiometricAvailability.unsupported &&
        authState.biometricAvailability != BiometricAvailability.notEnrolled;

    final String biometricSubtitle = switch (authState.biometricAvailability) {
      BiometricAvailability.unsupported =>
        'Biometric hardware unavailable on this device',
      BiometricAvailability.notEnrolled =>
        'Enroll Face ID or Fingerprint in system settings first',
      _ =>
        authState.isBiometricEnabled
            ? 'Enabled — unlock DormIn with Face ID or Fingerprint'
            : 'Use Face ID or Fingerprint to unlock your session',
    };

    return Scaffold(
      backgroundColor: bgColor,
      appBar: IosMinimalAppBar(
        title: 'Settings',
        onBack: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/account');
          }
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeader(label: 'APPEARANCE & PREFERENCES'),
                IosG2Card(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _ValueRow(
                        icon: CupertinoIcons.sun_max,
                        title: 'Appearance',
                        subtitle: 'Switch between Light, OLED Dark, or System',
                        value: settingsState.themeModeName,
                        onTap: () => _showThemeSheet(context, ref),
                        textColor: textColor,
                        secondaryColor: secondaryColor,
                      ),
                      Divider(height: 1, color: dividerColor),
                      _ValueRow(
                        icon: CupertinoIcons.globe,
                        title: 'Language',
                        subtitle: 'App display language',
                        value: settingsState.language,
                        onTap: () => _showLanguageSheet(context, ref),
                        textColor: textColor,
                        secondaryColor: secondaryColor,
                      ),
                      Divider(height: 1, color: dividerColor),
                      _SwitchRow(
                        icon: CupertinoIcons.lock_shield,
                        title: 'Biometric Lock',
                        subtitle: biometricSubtitle,
                        value: authState.isBiometricEnabled,
                        onChanged: biometricSupported
                            ? (enabled) async {
                                if (enabled) {
                                  final ok = await authNotifier
                                      .enableBiometrics();
                                  if (!ok && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Biometric verification failed or was cancelled.',
                                        ),
                                        backgroundColor: AppColors.appleRed,
                                      ),
                                    );
                                  }
                                } else {
                                  await authNotifier.disableBiometrics();
                                }
                              }
                            : null,
                        textColor: textColor,
                        secondaryColor: secondaryColor,
                      ),
                      Divider(height: 1, color: dividerColor),
                      _SwitchRow(
                        icon: CupertinoIcons.speaker_2,
                        title: 'In-App Sound',
                        subtitle: 'Subtle audio cues for operational actions',
                        value: settingsState.soundEnabled,
                        onChanged: (val) => settingsNotifier.toggleSound(val),
                        textColor: textColor,
                        secondaryColor: secondaryColor,
                      ),
                      Divider(height: 1, color: dividerColor),
                      _SwitchRow(
                        icon: CupertinoIcons.bell_slash,
                        title: 'Pause Notifications',
                        subtitle: 'Temporarily mute non-critical alerts',
                        value: settingsState.pauseNotifications,
                        onChanged: (val) =>
                            settingsNotifier.togglePauseNotifications(val),
                        textColor: textColor,
                        secondaryColor: secondaryColor,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                _SectionHeader(label: 'PERMISSIONS'),
                IosG2Card(
                  padding: EdgeInsets.zero,
                  child: _SwitchRow(
                    icon: CupertinoIcons.location,
                    title: 'Location Access',
                    subtitle: 'Enable location-based property services',
                    value: settingsState.locationAccess,
                    onChanged: (val) =>
                        settingsNotifier.toggleLocationAccess(val),
                    textColor: textColor,
                    secondaryColor: secondaryColor,
                  ),
                ),
                const SizedBox(height: 24),
                _SectionHeader(label: 'ACCOUNT & PRIVACY'),
                IosG2Card(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: AppShapes.decoration(
                              color: AppColors.appleRed.withValues(alpha: 0.12),
                              radius: 10,
                            ),
                            child: const Icon(
                              CupertinoIcons.trash,
                              color: AppColors.appleRed,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Deregister Account',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Permanently schedule closure of your owner account and revoke all active sessions under DPDP Act 2023 compliance.',
                        style: TextStyle(
                          fontSize: 13,
                          color: secondaryColor,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 14),
                      IosG2Button(
                        label: 'Request Account Closure',
                        variant: IosG2ButtonVariant.destructive,
                        height: 46,
                        onPressed: () =>
                            _showDeregisterConfirmationDialog(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showThemeSheet(BuildContext context, WidgetRef ref) {
    final current = ref.read(settingsNotifierProvider).themeModeName;
    const options = ['System', 'Light', 'Dark'];
    showIosG2BottomSheet<void>(
      context: context,
      title: 'Appearance',
      subtitle: 'Choose your preferred visual theme',
      builder: (sheetCtx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: options.map((option) {
          final isSelected = option == current;
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(
              option == 'Dark' ? 'OLED Dark' : option,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            trailing: isSelected
                ? const Icon(
                    CupertinoIcons.checkmark_alt,
                    color: AppColors.brandRose,
                  )
                : null,
            onTap: () {
              ref.read(settingsNotifierProvider.notifier).setThemeMode(option);
              Navigator.of(sheetCtx).pop();
            },
          );
        }).toList(),
      ),
    );
  }

  void _showLanguageSheet(BuildContext context, WidgetRef ref) {
    final current = ref.read(settingsNotifierProvider).language;
    const languages = ['English', 'Hindi', 'Malayalam', 'Tamil', 'Kannada'];
    showIosG2BottomSheet<void>(
      context: context,
      title: 'Display Language',
      builder: (sheetCtx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: languages.map((lang) {
          final isSelected = lang == current;
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(
              lang,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            trailing: isSelected
                ? const Icon(
                    CupertinoIcons.checkmark_alt,
                    color: AppColors.brandRose,
                  )
                : null,
            onTap: () {
              ref.read(settingsNotifierProvider.notifier).setLanguage(lang);
              Navigator.of(sheetCtx).pop();
            },
          );
        }).toList(),
      ),
    );
  }

  void _showDeregisterConfirmationDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => AlertDialog(
        shape: AppShapes.card(),
        title: const Row(
          children: [
            Icon(
              CupertinoIcons.exclamationmark_triangle_fill,
              color: AppColors.appleRed,
              size: 22,
            ),
            SizedBox(width: 8),
            Text('Deregister Account?'),
          ],
        ),
        content: const Text(
          'Are you sure you want to submit an account closure request? All sessions will be revoked and data purged after the statutory retention window.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Account deregistration request submitted.'),
                  backgroundColor: AppColors.appleRed,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.appleRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: isDark
              ? AppColors.darkTextSecondary
              : AppColors.lightTextSecondary,
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color textColor;
  final Color secondaryColor;

  const _SwitchRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    required this.textColor,
    required this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 21, color: textColor),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 12,
                      color: secondaryColor,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          CupertinoSwitch(
            value: value,
            activeTrackColor: AppColors.brandRose,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String value;
  final VoidCallback onTap;
  final Color textColor;
  final Color secondaryColor;

  const _ValueRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onTap,
    required this.textColor,
    required this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 21, color: textColor),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 12,
                        color: secondaryColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: secondaryColor,
              ),
            ),
            const SizedBox(width: 6),
            Icon(CupertinoIcons.chevron_right, size: 15, color: secondaryColor),
          ],
        ),
      ),
    );
  }
}
