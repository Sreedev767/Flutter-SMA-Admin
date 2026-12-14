class ResetPasswordRequestDto {
  final String email;
  final String newPassword;

  const ResetPasswordRequestDto({
    required this.email,
    required this.newPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'newPassword': newPassword,
    };
  }
}

class ResetPasswordResponseDto {
  final String message;

  const ResetPasswordResponseDto({required this.message});

  factory ResetPasswordResponseDto.fromJson(Map<String, dynamic> json) {
    return ResetPasswordResponseDto(
      message: json['message'] as String? ?? 'Password reset successful',
    );
  }
}
