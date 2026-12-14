import 'package:equatable/equatable.dart';
import 'user_model.dart';

class LoginResponse extends Equatable {
  final int rowNo;
  final UserModel user;
  final String accessToken;
  final String refreshToken;

  const LoginResponse({
    required this.rowNo,
    required this.user,
    required this.accessToken,
    this.refreshToken = '',
  });

  @override
  List<Object?> get props => [rowNo, user, accessToken, refreshToken];
}
