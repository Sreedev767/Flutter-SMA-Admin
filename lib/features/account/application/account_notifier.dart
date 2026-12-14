import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/application/auth_notifier.dart';
import '../domain/repositories/i_account_repository.dart';
import '../infrastructure/datasources/account_remote_data_source.dart';
import '../infrastructure/repositories/account_repository_impl.dart';
import 'account_state.dart';

final accountRemoteDataSourceProvider = Provider<IAccountRemoteDataSource>((
  ref,
) {
  final dio = ref.watch(dioProvider);
  return AccountRemoteDataSource(dio: dio);
});

final accountRepositoryProvider = Provider<IAccountRepository>((ref) {
  final remote = ref.watch(accountRemoteDataSourceProvider);
  return AccountRepositoryImpl(remoteDataSource: remote);
});

class AccountNotifier extends StateNotifier<AccountState> {
  final IAccountRepository _repository;
  final int authenticatedUserId;

  AccountNotifier(this._repository, {this.authenticatedUserId = 0})
    : super(AccountState.initial());

  Future<void> fetchAccountInfo(int userId) async {
    final targetUserId = userId > 0 ? userId : authenticatedUserId;
    if (targetUserId <= 0) {
      state = state.copyWith(
        status: AccountStatus.initial,
        clearError: true,
      );
      return;
    }

    state = state.copyWith(status: AccountStatus.loading, clearError: true);

    final result = await _repository.getAccountInfo(targetUserId);
    if (!mounted) return;

    result.fold(
      (failureMessage) {
        state = state.copyWith(
          status: AccountStatus.failure,
          errorMessage: failureMessage,
        );
      },
      (accountInfo) {
        state = state.copyWith(
          status: AccountStatus.success,
          accountInfo: accountInfo,
          clearError: true,
        );
      },
    );
  }

  Future<bool> saveProfile({
    required String fullName,
    required String mobile,
    required String email,
    required String username,
    String? profileImage,
  }) async {
    final userId = state.accountInfo.userId > 0
        ? state.accountInfo.userId
        : authenticatedUserId;

    state = state.copyWith(isSaving: true, clearError: true);

    final result = await _repository.updateUserProfile(
      userId: userId,
      fullName: fullName,
      email: email,
      mobile: mobile,
      username: username,
      profileImage: profileImage ?? state.accountInfo.profileImage,
    );
    if (!mounted) {
      return result.isRight();
    }

    return result.fold(
      (error) {
        state = state.copyWith(isSaving: false, errorMessage: error);
        return false;
      },
      (updated) {
        state = state.copyWith(
          status: AccountStatus.success,
          isSaving: false,
          accountInfo: state.accountInfo.copyWith(
            userId: updated.userId > 0 ? updated.userId : userId,
            fullName: fullName,
            mobile: mobile,
            email: email,
            username: username,
            profileImage: profileImage ?? state.accountInfo.profileImage,
          ),
          clearError: true,
        );
        return true;
      },
    );
  }

  void updateProfileInfo({
    String? fullName,
    String? mobile,
    String? email,
    String? username,
    String? profileImage,
  }) {
    final updated = state.accountInfo.copyWith(
      fullName: fullName ?? state.accountInfo.fullName,
      mobile: mobile ?? state.accountInfo.mobile,
      email: email ?? state.accountInfo.email,
      username: username ?? state.accountInfo.username,
      profileImage: profileImage ?? state.accountInfo.profileImage,
    );
    state = state.copyWith(accountInfo: updated);
  }
}

final accountNotifierProvider =
    StateNotifierProvider<AccountNotifier, AccountState>((ref) {
      final repository = ref.watch(accountRepositoryProvider);
      final authState = ref.watch(authNotifierProvider);
      final userId = authState.user.userId;
      final notifier = AccountNotifier(
        repository,
        authenticatedUserId: userId,
      );

      if (authState.isAuthenticated && userId > 0) {
        notifier.fetchAccountInfo(userId);
      }

      return notifier;
    });
