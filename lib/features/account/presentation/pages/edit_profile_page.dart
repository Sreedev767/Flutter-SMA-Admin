import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design/design.dart';
import '../../../../core/validation/domain/form_validators.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../application/account_notifier.dart';
import '../../application/account_state.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _fullNameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _usernameController;

  @override
  void initState() {
    super.initState();
    final accountState = ref.read(accountNotifierProvider);
    final authUser = ref.read(authNotifierProvider).user;
    final info = accountState.accountInfo;

    _fullNameController = TextEditingController(
      text: info.fullName.trim().isNotEmpty
          ? info.fullName.trim()
          : authUser.fullName.trim(),
    );
    _phoneController = TextEditingController(
      text: info.mobile ?? '',
    );
    _emailController = TextEditingController(
      text: info.email.trim().isNotEmpty
          ? info.email.trim()
          : authUser.email.trim(),
    );
    _usernameController = TextEditingController(
      text: info.username,
    );
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final cleanUsername = _usernameController.text.trim().replaceAll('@', '');
    final ok = await ref
        .read(accountNotifierProvider.notifier)
        .saveProfile(
          fullName: _fullNameController.text.trim(),
          mobile: _phoneController.text.trim(),
          email: _emailController.text.trim(),
          username: cleanUsername,
        );

    if (!mounted) return;
    final c = context.designColors;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profile saved to server.'),
          backgroundColor: c.success.accent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/account');
      }
    } else {
      final err =
          ref.read(accountNotifierProvider).errorMessage ??
          'Failed to update profile.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err),
          backgroundColor: c.danger.accent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountState = ref.watch(accountNotifierProvider);
    final c = context.designColors;
    final t = context.designText;

    return Scaffold(
      backgroundColor: c.background,
      appBar: const DrillDownHeader(
        title: 'Edit Profile',
        fallbackRoute: '/account',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: DesignSpacing.s20),
        child: MaxWidthContainer.form(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (accountState.errorMessage != null &&
                    accountState.errorMessage!.trim().isNotEmpty) ...[
                  ErrorState(
                    title: 'Profile update issue',
                    message: accountState.errorMessage!,
                    retryLabel: 'Retry',
                    onRetry: () {
                      final userId =
                          ref.read(authNotifierProvider).user.userId;
                      ref
                          .read(accountNotifierProvider.notifier)
                          .fetchAccountInfo(userId);
                    },
                  ),
                  const SizedBox(height: DesignSpacing.s16),
                ],
                Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: DesignRadii.decoration(
                      color: c.brandContainer,
                      radius: DesignRadii.sheet,
                      borderColor: c.brandBorder,
                    ),
                    child: Center(
                      child: Text(
                        accountState.accountInfo.initials,
                        style: t.display.copyWith(color: c.brandText),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: DesignSpacing.s24),
                if (accountState.status == AccountStatus.loading &&
                    _fullNameController.text.isEmpty &&
                    _emailController.text.isEmpty)
                  const SkeletonLoader.card(lines: 4)
                else
                  AppCard(
                    padding: const EdgeInsets.all(DesignSpacing.s20),
                    child: Column(
                      children: [
                        AppTextField(
                          label: 'Full Name',
                          hintText: 'Enter full name',
                          prefixIcon: CupertinoIcons.person,
                          controller: _fullNameController,
                          showClearButton: true,
                          showCharacterCounter: true,
                          validator: (v) => FormValidators.fullName(v ?? ''),
                          maxLength: FormValidators.maxNameLength,
                        ),
                        const SizedBox(height: DesignSpacing.s16),
                        AppTextField(
                          label: 'Mobile Number',
                          hintText: '+91 9876543210',
                          prefixIcon: CupertinoIcons.phone,
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          showClearButton: true,
                          validator: (v) =>
                              FormValidators.mobile(v ?? '', required: false),
                        ),
                        const SizedBox(height: DesignSpacing.s16),
                        AppTextField(
                          label: 'Email Address',
                          hintText: 'name@property.com',
                          prefixIcon: CupertinoIcons.mail,
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          showClearButton: true,
                          validator: (v) =>
                              FormValidators.email(v ?? '', required: true),
                        ),
                        const SizedBox(height: DesignSpacing.s16),
                        AppTextField(
                          label: 'Username',
                          hintText: 'username',
                          prefixIcon: CupertinoIcons.at,
                          controller: _usernameController,
                          showClearButton: true,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: DesignSpacing.s24),
                AppButton(
                  label: 'Save Changes',
                  isLoading: accountState.isSaving,
                  expand: true,
                  onPressed: _saveProfile,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
