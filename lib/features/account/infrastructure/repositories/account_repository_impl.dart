import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import '../../domain/entities/account_info.dart';
import '../../domain/repositories/i_account_repository.dart';
import '../datasources/account_remote_data_source.dart';

class AccountRepositoryImpl implements IAccountRepository {
  final IAccountRemoteDataSource remoteDataSource;

  AccountRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<String, AccountInfo>> getAccountInfo(int userId) async {
    try {
      final accountInfo = await remoteDataSource.getProfile(userId);
      return Right(accountInfo);
    } on DioException catch (e) {
      final message =
          e.response?.data is Map &&
              (e.response?.data as Map).containsKey('message')
          ? (e.response?.data as Map)['message'].toString()
          : e.message ?? 'Server error occurred while fetching account details';
      return Left(message);
    } catch (e) {
      return Left('Unexpected error: $e');
    }
  }

  @override
  Future<Either<String, AccountInfo>> updateUserProfile({
    required int userId,
    required String fullName,
    required String email,
    required String mobile,
    required String username,
    String? profileImage,
  }) async {
    try {
      final updated = await remoteDataSource.updateUserProfile(
        userId: userId,
        fullName: fullName,
        email: email,
        mobile: mobile,
        username: username,
        profileImage: profileImage,
      );
      return Right(updated);
    } on DioException catch (e) {
      final message =
          e.response?.data is Map &&
              (e.response?.data as Map).containsKey('message')
          ? (e.response?.data as Map)['message'].toString()
          : e.message ?? 'Server error occurred while updating profile';
      return Left(message);
    } catch (e) {
      return Left('Unexpected error: $e');
    }
  }
}
