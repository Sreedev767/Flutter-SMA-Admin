/// Domain exceptions for the Unified Finance & Payments module.
///
/// Explicitly separates plan/RBAC HTTP `403` locks from immutable-ledger
/// HTTP `409` conflicts so individual sections (e.g., Full P&L) can display
/// [IosPremiumLockBanner] while permitted rent collection stays active.
class FinanceFeatureLockedException implements Exception {
  final String errorCode;
  final String message;
  final String? requiredFeature;

  const FinanceFeatureLockedException({
    required this.errorCode,
    required this.message,
    this.requiredFeature,
  });

  bool get isPremiumPlanRequired => errorCode == 'PREMIUM_PLAN_REQUIRED';
  bool get isOwnerOnly => errorCode == 'OWNER_ONLY_CAPABILITY';

  @override
  String toString() =>
      'FinanceFeatureLockedException($errorCode, feature=$requiredFeature): $message';
}

/// Thrown when the backend rejects a mutation on an immutable settled or
/// already-reversed payment (`409 PAYMENT_IMMUTABLE` / `PAYMENT_ALREADY_REVERSED`).
class PaymentImmutableException implements Exception {
  final String errorCode;
  final String message;

  const PaymentImmutableException({
    required this.errorCode,
    required this.message,
  });

  bool get isAlreadyReversed => errorCode == 'PAYMENT_ALREADY_REVERSED';

  @override
  String toString() => 'PaymentImmutableException($errorCode): $message';
}
