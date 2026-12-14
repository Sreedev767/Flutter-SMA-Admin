import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/validation/domain/form_validators.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../application/account_notifier.dart';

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
      text: info.fullName.isNotEmpty ? info.fullName : authUser.fullName,
    );
    _phoneController = TextEditingController(
      text: info.mobile ?? '',
    );
    _emailController = TextEditingController(
      text: info.email.isNotEmpty ? info.email : authUser.email,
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

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile saved to server.'),
          backgroundColor: AppColors.appleGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (context.canPop()) {
        context.pop();
      }
    } else {
      final err =
          ref.read(accountNotifierProvider).errorMessage ??
          'Failed to update profile.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err),
          backgroundColor: AppColors.appleRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountState = ref.watch(accountNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: IosMinimalAppBar(
        title: 'Edit Profile',
        onBack: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/account');
          }
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: AppShapes.decoration(
                        color: AppColors.brandRose.withValues(alpha: 0.14),
                        radius: 26,
                        borderColor: AppColors.brandRose.withValues(alpha: 0.35),
                      ),
                      child: Center(
                        child: Text(
                          accountState.accountInfo.initials,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandRose,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  IosG2Card(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        IosG2TextField(
                          label: 'Full Name',
                          hintText: 'Enter full name',
                          prefixIcon: CupertinoIcons.person,
                          controller: _fullNameController,
                          validator: (v) => FormValidators.fullName(v ?? ''),
                          maxLength: FormValidators.maxNameLength,
                        ),
                        const SizedBox(height: 14),
                        IosG2TextField(
                          label: 'Mobile Number',
                          hintText: '+91 9876543210',
                          prefixIcon: CupertinoIcons.phone,
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          validator: (v) =>
                              FormValidators.mobile(v ?? '', required: false),
                        ),
                        const SizedBox(height: 14),
                        IosG2TextField(
                          label: 'Email Address',
                          hintText: 'name@property.com',
                          prefixIcon: CupertinoIcons.mail,
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) =>
                              FormValidators.email(v ?? '', required: true),
                        ),
                        const SizedBox(height: 14),
                        IosG2TextField(
                          label: 'Username',
                          hintText: 'username',
                          prefixIcon: CupertinoIcons.at,
                          controller: _usernameController,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  IosG2Button(
                    label: 'Save Changes',
                    isLoading: accountState.isSaving,
                    onPressed: _saveProfile,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
