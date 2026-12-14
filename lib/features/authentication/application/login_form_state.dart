import 'package:equatable/equatable.dart';

class LoginFormState extends Equatable {
  final String email;
  final String password;
  final String otpCode;
  final bool isSubmitting;
  final bool isCheckingEmail;
  final bool isRequestingOtp;
  final bool isResettingPassword;
  final bool isPasswordVisible;
  final bool rememberMe;
  final String? emailError;
  final String? passwordError;
  final String? otpError;
  final String? errorMessage;
  final String? successMessage;
  final String? emailCheckResultToken;

  const LoginFormState({
    required this.email,
    required this.password,
    this.otpCode = '',
    required this.isSubmitting,
    required this.isCheckingEmail,
    this.isRequestingOtp = false,
    required this.isResettingPassword,
    required this.isPasswordVisible,
    required this.rememberMe,
    this.emailError,
    this.passwordError,
    this.otpError,
    this.errorMessage,
    this.successMessage,
    this.emailCheckResultToken,
  });

  factory LoginFormState.initial() => const LoginFormState(
    email: '',
    password: '',
    otpCode: '',
    isSubmitting: false,
    isCheckingEmail: false,
    isRequestingOtp: false,
    isResettingPassword: false,
    isPasswordVisible: false,
    rememberMe: false,
  );

  LoginFormState copyWith({
    String? email,
    String? password,
    String? otpCode,
    bool? isSubmitting,
    bool? isCheckingEmail,
    bool? isRequestingOtp,
    bool? isResettingPassword,
    bool? isPasswordVisible,
    bool? rememberMe,
    String? emailError,
    String? passwordError,
    String? otpError,
    String? errorMessage,
    String? successMessage,
    String? emailCheckResultToken,
  }) {
    return LoginFormState(
      email: email ?? this.email,
      password: password ?? this.password,
      otpCode: otpCode ?? this.otpCode,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isCheckingEmail: isCheckingEmail ?? this.isCheckingEmail,
      isRequestingOtp: isRequestingOtp ?? this.isRequestingOtp,
      isResettingPassword: isResettingPassword ?? this.isResettingPassword,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      rememberMe: rememberMe ?? this.rememberMe,
      emailError: emailError,
      passwordError: passwordError,
      otpError: otpError,
      errorMessage: errorMessage,
      successMessage: successMessage,
      emailCheckResultToken:
          emailCheckResultToken ?? this.emailCheckResultToken,
    );
  }

  @override
  List<Object?> get props => [
    email,
    password,
    otpCode,
    isSubmitting,
    isCheckingEmail,
    isRequestingOtp,
    isResettingPassword,
    isPasswordVisible,
    rememberMe,
    emailError,
    passwordError,
    otpError,
    errorMessage,
    successMessage,
    emailCheckResultToken,
  ];
}
