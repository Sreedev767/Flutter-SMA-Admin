import 'package:fpdart/fpdart.dart';
import '../entities/account_info.dart';

abstract class IAccountRepository {
  Future<Either<String, AccountInfo>> getAccountInfo(int userId);
  Future<Either<String, AccountInfo>> updateUserProfile({
    required int userId,
    required String fullName,
    required String email,
    required String mobile,
    required String username,
    String? profileImage,
  });
}
