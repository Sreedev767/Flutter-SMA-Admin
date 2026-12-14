import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/validation/domain/form_validators.dart';
import '../domain/repositories/i_auth_repository.dart';
import 'auth_notifier.dart';
import 'login_form_state.dart';

class LoginFormNotifier extends StateNotifier<LoginFormState> {
  final IAuthRepository _authRepository;
  final AuthNotifier _authNotifier;

  LoginFormNotifier(
    this._authRepository,
    this._authNotifier,
  ) : super(LoginFormState.initial());

  void emailChanged(String value) {
    state = state.copyWith(
      email: value,
      emailError: null,
      errorMessage: null,
    );
  }

  void passwordChanged(String value) {
    state = state.copyWith(
      password: value,
      passwordError: null,
      errorMessage: null,
    );
  }

  void otpChanged(String value) {
    state = state.copyWith(
      otpCode: value,
      otpError: null,
      errorMessage: null,
    );
  }

  void togglePasswordVisibility() {
    state = state.copyWith(isPasswordVisible: !state.isPasswordVisible);
  }

  void toggleRememberMe(bool? value) {
    state = state.copyWith(rememberMe: value ?? false);
  }

  bool _validateForm() {
    String? emailErr;
    String? passwordErr;

    if (state.email.trim().isEmpty) {
      emailErr = 'Email address is required';
    } else if (!RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,6}$',
    ).hasMatch(state.email.trim())) {
      emailErr = 'Please enter a valid email address';
    }

    if (state.password.isEmpty) {
      passwordErr = 'Password is required';
    } else if (state.password.length < 6) {
      passwordErr = 'Password must be at least 6 characters';
    }

    if (emailErr != null || passwordErr != null) {
      state = state.copyWith(
        emailError: emailErr,
        passwordError: passwordErr,
      );
      return false;
    }
    return true;
  }

  Future<void> submitLogin() async {
    if (!_validateForm()) return;

    state = state.copyWith(isSubmitting: true, errorMessage: null);

    await _authNotifier.login(
      email: state.email.trim(),
      password: state.password,
    );

    state = state.copyWith(isSubmitting: false);
  }

  bool validateEmailOnly() {
    if (state.email.trim().isEmpty) {
      state = state.copyWith(emailError: 'Please enter your email address');
      return false;
    } else if (!RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,6}$',
    ).hasMatch(state.email.trim())) {
      state = state.copyWith(emailError: 'Please enter a valid email address');
      return false;
    }
    state = state.copyWith(emailError: null);
    return true;
  }

  /// Step 1 of 2-step OTP Password Reset: POST /api/Auth/request-password-reset-otp
  Future<bool> requestPasswordResetOtp() async {
    if (!validateEmailOnly()) {
      return false;
    }

    state = state.copyWith(
      isCheckingEmail: true,
      isRequestingOtp: true,
      errorMessage: null,
      successMessage: null,
    );

    final result = await _authRepository.requestPasswordResetOtp(
      email: state.email.trim(),
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isCheckingEmail: false,
          isRequestingOtp: false,
          errorMessage: failure.message,
        );
        return false;
      },
      (message) {
        state = state.copyWith(
          isCheckingEmail: false,
          isRequestingOtp: false,
          successMessage: message,
        );
        return true;
      },
    );
  }

  Future<bool> checkEmailExist() async {
    if (!validateEmailOnly()) {
      return false;
    }

    state = state.copyWith(
      isCheckingEmail: true,
      errorMessage: null,
      successMessage: null,
    );

    final result = await _authRepository.checkEmailExist(
      email: state.email.trim(),
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isCheckingEmail: false,
          errorMessage: failure.message,
        );
        return false;
      },
      (tokenResult) {
        state = state.copyWith(
          isCheckingEmail: false,
          emailCheckResultToken: tokenResult,
          successMessage: 'Email verified successfully',
        );
        return true;
      },
    );
  }

  /// Step 2 of 2-step OTP Password Reset: POST /api/Auth/reset-password
  Future<bool> resetPassword({
    required String otpCode,
    required String newPassword,
  }) async {
    if (state.email.trim().isEmpty) {
      state = state.copyWith(
        emailError: 'Email is required for password reset',
      );
      return false;
    }
    final cleanOtp = otpCode.trim();
    if (cleanOtp.length != 6 || int.tryParse(cleanOtp) == null) {
      state = state.copyWith(otpError: 'Enter the 6-digit OTP sent to email');
      return false;
    }
    if (newPassword.isEmpty) {
      state = state.copyWith(errorMessage: 'New password is required');
      return false;
    }
    final strengthError = FormValidators.newPassword(newPassword);
    if (strengthError != null) {
      state = state.copyWith(errorMessage: strengthError);
      return false;
    }

    state = state.copyWith(
      isResettingPassword: true,
      otpCode: cleanOtp,
      otpError: null,
      errorMessage: null,
      successMessage: null,
    );

    final result = await _authRepository.resetPassword(
      email: state.email.trim(),
      otpCode: cleanOtp,
      newPassword: newPassword,
    );

    return result.fold(
      (failure) {
        state = state.copyWith(
          isResettingPassword: false,
          errorMessage: failure.message,
        );
        return false;
      },
      (message) {
        state = state.copyWith(
          isResettingPassword: false,
          otpCode: '',
          successMessage: message,
        );
        return true;
      },
    );
  }
}

/// Persists form state cleanly across `/forgot-password` -> `/reset-password`
/// navigation without prematurely losing email/OTP context via `.autoDispose`.
final loginFormNotifierProvider =
    StateNotifierProvider<LoginFormNotifier, LoginFormState>((ref) {
      final repository = ref.watch(authRepositoryProvider);
      final authNotifier = ref.watch(authNotifierProvider.notifier);
      return LoginFormNotifier(repository, authNotifier);
    });
