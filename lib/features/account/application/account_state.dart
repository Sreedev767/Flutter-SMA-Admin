import 'package:equatable/equatable.dart';
import '../domain/entities/account_info.dart';

enum AccountStatus { initial, loading, success, failure }

class AccountState extends Equatable {
  final AccountStatus status;
  final AccountInfo accountInfo;
  final bool isSaving;
  final String? errorMessage;

  const AccountState({
    required this.status,
    required this.accountInfo,
    this.isSaving = false,
    this.errorMessage,
  });

  factory AccountState.initial() {
    return const AccountState(
      status: AccountStatus.initial,
      accountInfo: AccountInfo.empty(),
      isSaving: false,
      errorMessage: null,
    );
  }

  AccountState copyWith({
    AccountStatus? status,
    AccountInfo? accountInfo,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AccountState(
      status: status ?? this.status,
      accountInfo: accountInfo ?? this.accountInfo,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, accountInfo, isSaving, errorMessage];
}
