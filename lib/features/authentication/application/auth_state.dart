import 'package:equatable/equatable.dart';
import '../domain/entities/biometric_status.dart';
import '../domain/entities/user_model.dart';
import '../domain/failures/auth_failure.dart';

enum AuthStatus {
  initial,
  loading,
  checkingStorage,
  checkingWorkspace,
  checkingConnectivity,
  waitingForInternet,
  checkingToken,
  awaitingBiometric,
  refreshingToken,
  restoringWorkspace,
  synchronizing,
  authenticated,
  maintenance,
  sessionLocked,
  sessionExpired,
  unauthenticated,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final UserModel user;
  final String accessToken;
  final bool isBiometricEnabled;
  final BiometricAvailability biometricAvailability;
  final List<BiometricTypeInfo> availableBiometrics;
  final int biometricFailureCount;
  final DateTime? cooldownUntil;
  final bool isOffline;
  final bool isMaintenance;
  final int queueCount;
  final DateTime? lastSyncTimestamp;
  final AuthFailure? failure;

  const AuthState({
    required this.status,
    required this.user,
    required this.accessToken,
    this.isBiometricEnabled = false,
    this.biometricAvailability = BiometricAvailability.disabled,
    this.availableBiometrics = const [],
    this.biometricFailureCount = 0,
    this.cooldownUntil,
    this.isOffline = false,
    this.isMaintenance = false,
    this.queueCount = 0,
    this.lastSyncTimestamp,
    this.failure,
  });

  factory AuthState.initial() => const AuthState(
        status: AuthStatus.initial,
        user: UserModel.empty(),
        accessToken: '',
      );

  factory AuthState.loading() => const AuthState(
        status: AuthStatus.loading,
        user: UserModel.empty(),
        accessToken: '',
      );

  factory AuthState.waitingForInternet() => const AuthState(
        status: AuthStatus.waitingForInternet,
        user: UserModel.empty(),
        accessToken: '',
        isOffline: true,
      );

  factory AuthState.authenticated({
    required UserModel user,
    required String accessToken,
    bool isBiometricEnabled = false,
  }) =>
      AuthState(
        status: AuthStatus.authenticated,
        user: user,
        accessToken: accessToken,
        isBiometricEnabled: isBiometricEnabled,
        isOffline: false,
        isMaintenance: false,
      );

  factory AuthState.unauthenticated([AuthFailure? failure]) => AuthState(
        status: AuthStatus.unauthenticated,
        user: const UserModel.empty(),
        accessToken: '',
        failure: failure,
      );

  factory AuthState.sessionExpired() => const AuthState(
        status: AuthStatus.sessionExpired,
        user: UserModel.empty(),
        accessToken: '',
        failure: SessionExpiredFailure(),
      );

  factory AuthState.maintenance() => const AuthState(
        status: AuthStatus.maintenance,
        user: UserModel.empty(),
        accessToken: '',
        isMaintenance: true,
        failure: MaintenanceFailure(),
      );

  factory AuthState.sessionLocked() => const AuthState(
        status: AuthStatus.sessionLocked,
        user: UserModel.empty(),
        accessToken: '',
      );

  factory AuthState.awaitingBiometric({
    required bool isBiometricEnabled,
  }) =>
      AuthState(
        status: AuthStatus.awaitingBiometric,
        user: const UserModel.empty(),
        accessToken: '',
        isBiometricEnabled: isBiometricEnabled,
      );

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? accessToken,
    bool? isBiometricEnabled,
    BiometricAvailability? biometricAvailability,
    List<BiometricTypeInfo>? availableBiometrics,
    int? biometricFailureCount,
    DateTime? cooldownUntil,
    bool? isOffline,
    bool? isMaintenance,
    int? queueCount,
    DateTime? lastSyncTimestamp,
    AuthFailure? failure,
    bool clearFailure = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      accessToken: accessToken ?? this.accessToken,
      isBiometricEnabled: isBiometricEnabled ?? this.isBiometricEnabled,
      biometricAvailability: biometricAvailability ?? this.biometricAvailability,
      availableBiometrics: availableBiometrics ?? this.availableBiometrics,
      biometricFailureCount: biometricFailureCount ?? this.biometricFailureCount,
      cooldownUntil: cooldownUntil ?? this.cooldownUntil,
      isOffline: isOffline ?? this.isOffline,
      isMaintenance: isMaintenance ?? this.isMaintenance,
      queueCount: queueCount ?? this.queueCount,
      lastSyncTimestamp: lastSyncTimestamp ?? this.lastSyncTimestamp,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        accessToken,
        isBiometricEnabled,
        biometricAvailability,
        availableBiometrics,
        biometricFailureCount,
        cooldownUntil,
        isOffline,
        isMaintenance,
        queueCount,
        lastSyncTimestamp,
        failure,
      ];
}
