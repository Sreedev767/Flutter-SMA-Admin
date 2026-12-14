import '../../domain/entities/login_response.dart';
import 'user_dto.dart';

class LoginResponseDto {
  final int rowNo;
  final UserDto? responseModel;
  final String accessToken;
  final String refreshToken;

  const LoginResponseDto({
    required this.rowNo,
    required this.responseModel,
    required this.accessToken,
    this.refreshToken = '',
  });

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) {
    return LoginResponseDto(
      rowNo: json['rowNo'] as int? ?? 1,
      responseModel: json['responseModel'] != null
          ? UserDto.fromJson(json['responseModel'] as Map<String, dynamic>)
          : null,
      accessToken:
          json['accessToken'] as String? ?? json['token'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rowNo': rowNo,
      'responseModel': responseModel?.toJson(),
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }

  LoginResponse toDomain() {
    return LoginResponse(
      rowNo: rowNo,
      user:
          responseModel?.toDomain() ??
          const UserDto(
            userId: 0,
            fullName: '',
            email: '',
            role: '',
            propertyType: '',
            propertyId: 0,
            isAdmin: false,
            isStaff: false,
            isSuperSuperAdmin: false,
            isSuperAdmin: false,
            subscriptionStatus: false,
            subscriptionExpiry: false,
          ).toDomain(),
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }
}
