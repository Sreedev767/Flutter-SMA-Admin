import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../../core/network/sp_result_parser.dart';
import '../../domain/entities/account_info.dart';

abstract class IAccountRemoteDataSource {
  Future<AccountInfo> getProfile(int userId);
  Future<AccountInfo> updateUserProfile({
    required int userId,
    required String fullName,
    required String email,
    required String mobile,
    required String username,
    String? profileImage,
  });
}

class AccountRemoteDataSource implements IAccountRemoteDataSource {
  final Dio dio;

  AccountRemoteDataSource({required this.dio});

  @override
  Future<AccountInfo> getProfile(int userId) async {
    final response = await dio.post(
      '/api/Admin/GetProfile',
      data: {
        'Parameter': jsonEncode({'userId': userId}),
        'BusinessUnit': 'DormIn',
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      final accountMap = _extractAccountMap(response.data);
      if (accountMap != null) {
        return AccountInfo.fromJson(accountMap);
      }
    }

    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      error: 'Failed to parse account profile response',
    );
  }

  @override
  Future<AccountInfo> updateUserProfile({
    required int userId,
    required String fullName,
    required String email,
    required String mobile,
    required String username,
    String? profileImage,
  }) async {
    final payload = <String, dynamic>{
      'userId': userId,
      'fullName': fullName,
      'email': email,
      'mobile': mobile,
      'username': username,
      if (profileImage != null && profileImage.isNotEmpty)
        'profileImage': profileImage,
    };

    final response = await dio.post(
      '/api/AdminConfig/UpdateUserProfile',
      data: {
        'BusinessUnit': 'DormIn',
        'Parameter': jsonEncode(payload),
      },
    );

    if (response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300) {
      SpResultParser.assertMutationSuccess(
        response.data,
        fallbackMessage: 'Failed to update user profile.',
      );
      final parsed = _extractAccountMap(response.data);
      if (parsed != null && parsed.containsKey('fullName')) {
        return AccountInfo.fromJson(parsed);
      }
      return const AccountInfo.empty().copyWith(
        userId: userId,
        fullName: fullName,
        email: email,
        mobile: mobile,
        username: username,
        profileImage: profileImage,
      );
    }

    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      error: 'Failed to update user profile',
    );
  }

  Map<String, dynamic>? _extractAccountMap(dynamic resData) {
    return SpResultParser.extractSingleMap(resData);
  }
}
