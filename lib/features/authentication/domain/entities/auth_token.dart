import 'package:equatable/equatable.dart';

class AuthToken extends Equatable {
  final String accessToken;
  final String refreshToken;

  const AuthToken({
    required this.accessToken,
    this.refreshToken = '',
  });

  const AuthToken.empty() : accessToken = '', refreshToken = '';

  bool get isEmpty => accessToken.isEmpty;
  bool get isNotEmpty => accessToken.isNotEmpty;

  @override
  List<Object?> get props => [accessToken, refreshToken];
}
