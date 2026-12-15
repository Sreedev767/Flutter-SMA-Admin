import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design/design.dart';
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

    final c = context.designColors;
    final t = context.designText;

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
      backgroundColor: c.background,
      appBar: const DrillDownHeader(
        title: 'Settings',
        fallbackRoute: '/account',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: DesignSpacing.s16),
        child: MaxWidthContainer.form(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SettingsGroupLabel(label: 'APPEARANCE & PREFERENCES'),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _ValueRow(
                      icon: CupertinoIcons.sun_max,
                      title: 'Appearance',
                      subtitle: 'Switch between Light, OLED Dark, or System',
                      value: settingsState.themeModeName,
                      onTap: () => _showThemeSheet(context, ref),
                    ),
                    Divider(height: 1, color: c.divider),
                    _ValueRow(
                      icon: CupertinoIcons.globe,
                      title: 'Language',
                      subtitle: 'App display language',
                      value: settingsState.language,
                      onTap: () => _showLanguageSheet(context, ref),
                    ),
                    Divider(height: 1, color: c.divider),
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
                                  final snackColors = context.designColors;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text(
                                        'Biometric verification failed or was cancelled.',
                                      ),
                                      backgroundColor:
                                          snackColors.danger.accent,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              } else {
                                await authNotifier.disableBiometrics();
                              }
                            }
                          : null,
                    ),
                    Divider(height: 1, color: c.divider),
                    _SwitchRow(
                      icon: CupertinoIcons.speaker_2,
                      title: 'In-App Sound',
                      subtitle: 'Subtle audio cues for operational actions',
                      value: settingsState.soundEnabled,
                      onChanged: (val) => settingsNotifier.toggleSound(val),
                    ),
                    Divider(height: 1, color: c.divider),
                    _SwitchRow(
                      icon: CupertinoIcons.bell_slash,
                      title: 'Pause Notifications',
                      subtitle: 'Temporarily mute non-critical alerts',
                      value: settingsState.pauseNotifications,
                      onChanged: (val) =>
                          settingsNotifier.togglePauseNotifications(val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DesignSpacing.s24),
              const _SettingsGroupLabel(label: 'PERMISSIONS'),
              AppCard(
                padding: EdgeInsets.zero,
                child: _SwitchRow(
                  icon: CupertinoIcons.location,
                  title: 'Location Access',
                  subtitle: 'Enable location-based property services',
                  value: settingsState.locationAccess,
                  onChanged: (val) =>
                      settingsNotifier.toggleLocationAccess(val),
                ),
              ),
              const SizedBox(height: DesignSpacing.s24),
              const _SettingsGroupLabel(label: 'ACCOUNT & PRIVACY'),
              AppCard(
                padding: const EdgeInsets.all(DesignSpacing.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: DesignRadii.decoration(
                            color: c.danger.background,
                            radius: DesignRadii.chip,
                            borderColor: c.danger.border,
                          ),
                          child: Icon(
                            CupertinoIcons.trash,
                            color: c.danger.accent,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: DesignSpacing.s12),
                        Expanded(
                          child: Text(
                            'Deregister Account',
                            style: t.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: DesignSpacing.s8),
                    Text(
                      'Permanently schedule closure of your owner account and revoke all active sessions under DPDP Act 2023 compliance.',
                      style: t.body.copyWith(color: c.textSecondary),
                    ),
                    const SizedBox(height: DesignSpacing.s16),
                    AppButton(
                      label: 'Request Account Closure',
                      variant: AppButtonVariant.destructive,
                      expand: true,
                      onPressed: () =>
                          _showDeregisterConfirmationDialog(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DesignSpacing.s24),
            ],
          ),
        ),
      ),
    );
  }

  void _showThemeSheet(BuildContext context, WidgetRef ref) {
    final current = ref.read(settingsNotifierProvider).themeModeName;
    const options = ['System', 'Light', 'Dark'];
    showDesignBottomSheet<void>(
      context: context,
      title: 'Appearance',
      subtitle: 'Choose your preferred visual theme',
      bodyBuilder: (sheetCtx) {
        final c = sheetCtx.designColors;
        final t = sheetCtx.designText;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((option) {
            final isSelected = option == current;
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: DesignSpacing.s4,
              ),
              minVerticalPadding: DesignSpacing.s12,
              title: Text(
                option == 'Dark' ? 'OLED Dark' : option,
                style: t.bodyStrong.copyWith(color: c.textPrimary),
              ),
              trailing: isSelected
                  ? Icon(
                      CupertinoIcons.checkmark_alt,
                      color: c.brandPrimary,
                    )
                  : null,
              onTap: () {
                ref.read(settingsNotifierProvider.notifier).setThemeMode(option);
                Navigator.of(sheetCtx).pop();
              },
            );
          }).toList(),
        );
      },
    );
  }

  void _showLanguageSheet(BuildContext context, WidgetRef ref) {
    final current = ref.read(settingsNotifierProvider).language;
    const languages = ['English', 'Hindi', 'Malayalam', 'Tamil', 'Kannada'];
    showDesignBottomSheet<void>(
      context: context,
      title: 'Display Language',
      bodyBuilder: (sheetCtx) {
        final c = sheetCtx.designColors;
        final t = sheetCtx.designText;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: languages.map((lang) {
            final isSelected = lang == current;
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: DesignSpacing.s4,
              ),
              minVerticalPadding: DesignSpacing.s12,
              title: Text(
                lang,
                style: t.bodyLarge.copyWith(
                  fontWeight: FontWeight.w500,
                  color: c.textPrimary,
                ),
              ),
              trailing: isSelected
                  ? Icon(
                      CupertinoIcons.checkmark_alt,
                      color: c.brandPrimary,
                    )
                  : null,
              onTap: () {
                ref.read(settingsNotifierProvider.notifier).setLanguage(lang);
                Navigator.of(sheetCtx).pop();
              },
            );
          }).toList(),
        );
      },
    );
  }

  void _showDeregisterConfirmationDialog(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: c.surface,
        shape: DesignRadii.cardShape(side: BorderSide(color: c.divider)),
        title: Row(
          children: [
            Icon(
              CupertinoIcons.exclamationmark_triangle_fill,
              color: c.danger.accent,
              size: 22,
            ),
            const SizedBox(width: DesignSpacing.s8),
            Expanded(
              child: Text(
                'Deregister Account?',
                style: t.title.copyWith(color: c.textPrimary),
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to submit an account closure request? All sessions will be revoked and data purged after the statutory retention window.',
          style: t.body.copyWith(color: c.textSecondary),
        ),
        actions: [
          AppButton(
            label: 'Cancel',
            variant: AppButtonVariant.text,
            size: AppButtonSize.compact,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          AppButton(
            label: 'Confirm',
            variant: AppButtonVariant.destructive,
            size: AppButtonSize.compact,
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'Account deregistration request submitted.',
                  ),
                  backgroundColor: c.danger.accent,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SettingsGroupLabel extends StatelessWidget {
  final String label;
  const _SettingsGroupLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(
          left: DesignSpacing.s4,
          bottom: DesignSpacing.s8,
        ),
        child: Text(
          label,
          style: t.caption.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: c.textSecondary,
          ),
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

  const _SwitchRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: DesignSpacing.minTouchTarget,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: DesignSpacing.s16,
          vertical: DesignSpacing.s12,
        ),
        child: Row(
          children: [
            Icon(icon, size: 21, color: c.textPrimary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: t.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Semantics(
              label: title,
              toggled: value,
              child: CupertinoSwitch(
                value: value,
                activeTrackColor: c.brandPrimary,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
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

  const _ValueRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Semantics(
      button: true,
      label: '$title: $value',
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: DesignSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignSpacing.s16,
              vertical: 14,
            ),
            child: Row(
              children: [
                Icon(icon, size: 21, color: c.textPrimary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: t.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: t.caption.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: DesignSpacing.s8),
                Text(
                  value,
                  style: t.body.copyWith(
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 15,
                  color: c.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
