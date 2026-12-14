import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/features/finance/application/finance_notifier.dart';
import 'package:admin_app/features/finance/domain/repositories/i_finance_repository.dart';
import 'package:admin_app/features/finance/infrastructure/dtos/finance_dtos.dart';
import 'package:admin_app/features/report/presentation/finance_dashboard/finance_dashboard_page.dart';

class _OnlineConnectivityService implements IConnectivityService {
  @override
  Future<ConnectivityStatus> checkStatus() async => ConnectivityStatus.online;

  @override
  void dispose() {}

  @override
  Future<bool> hasInternetConnection() async => true;

  @override
  Stream<ConnectivityStatus> get onConnectivityChanged => const Stream.empty();
}

class _FixedActivePropertyIdNotifier extends ActivePropertyIdNotifier {
  _FixedActivePropertyIdNotifier(int id) : super() {
    state = id;
  }
}

class _FakeFinanceRepository implements IFinanceRepository {
  RecordRentPaymentPayload? lastRecordedRent;
  ReversePaymentPayload? lastReversed;

  @override
  Future<List<PaymentCategorySummaryDto>> fetchCategorySummary({
    required int propertyId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async => const [];

  @override
  Future<List<PaymentLedgerItemDto>> fetchFeeHistory({
    required int propertyId,
    int? bookingId,
  }) async => const [];

  @override
  Future<List<MonthlyProfitLossPointDto>> fetchMonthlyProfitLoss({
    required int propertyId,
    int months = 6,
  }) async => const [
    MonthlyProfitLossPointDto(
      monthLabel: 'Feb',
      income: 62000,
      expense: 18000,
      netProfit: 44000,
    ),
    MonthlyProfitLossPointDto(
      monthLabel: 'Mar',
      income: 74000,
      expense: 21000,
      netProfit: 53000,
    ),
  ];

  @override
  Future<PaymentLedgerItemDto?> fetchPaymentDetails({
    required int propertyId,
    required int paymentId,
  }) async => null;

  @override
  Future<List<PaymentLedgerItemDto>> fetchPaymentLogs({
    required int propertyId,
    int pageNumber = 1,
    int pageSize = 50,
  }) async => const [];

  @override
  Future<FinanceSummaryDto> fetchPaymentSummary({
    required int propertyId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async => const FinanceSummaryDto(
    totalCollected: 74000,
    pendingDues: 8500,
    totalExpenses: 21000,
    netProfit: 53000,
    cashTotal: 19000,
    upiTotal: 45000,
    bankTotal: 10000,
    periodLabel: 'April 2026',
  );

  @override
  Future<List<PaymentLedgerItemDto>> fetchPayments({
    required int propertyId,
    int pageNumber = 1,
    int pageSize = 50,
    String? paymentType,
    String? category,
    String? search,
  }) async => [
    PaymentLedgerItemDto(
      paymentId: 101,
      receiptNumber: 'RCP-101',
      propertyId: propertyId,
      tenantName: 'Karthik Rao',
      roomNumber: '101',
      bedNumber: 'A',
      amount: 9000,
      paymentMode: 'UPI',
      paymentType: 'Income',
      category: 'Rent',
      status: 'Paid',
      paymentDate: DateTime(2026, 4, 8),
    ),
    PaymentLedgerItemDto(
      paymentId: 102,
      receiptNumber: 'EXP-102',
      propertyId: propertyId,
      amount: 4200,
      paymentMode: 'UPI',
      paymentType: 'Expense',
      category: 'EB/Electricity',
      notes: 'BESCOM Electricity Bill',
      status: 'Paid',
      paymentDate: DateTime(2026, 4, 9),
    ),
  ];

  @override
  Future<List<PendingRentItemDto>> fetchPendingPayments({
    required int propertyId,
  }) async => [
    PendingRentItemDto(
      paymentId: 201,
      bookingId: 55,
      propertyId: propertyId,
      tenantName: 'Ananya Iyer',
      tenantPhone: '9876543210',
      roomNumber: '204',
      bedNumber: 'B',
      dueAmount: 8500,
      daysOverdue: 3,
      billingPeriod: 'April 2026',
      dueDate: DateTime(2026, 4, 5),
    ),
  ];

  @override
  Future<List<PaymentLedgerItemDto>> getQueuedOfflineExpenses({
    required int propertyId,
  }) async => const [];

  @override
  Future<FinanceWriteResult> logExpense(
    LogExpensePayload payload, {
    bool allowOfflineQueue = true,
  }) async {
    return FinanceWriteResult(
      paymentId: 301,
      queuedOffline: false,
      message: 'Expense logged successfully.',
      receiptItem: PaymentLedgerItemDto(
        paymentId: 301,
        receiptNumber: 'EXP-301',
        propertyId: payload.propertyId,
        amount: payload.amount,
        paymentMode: payload.paymentMode,
        paymentType: 'Expense',
        category: payload.category,
        notes: payload.description,
      ),
    );
  }

  @override
  Future<FinanceWriteResult> recordRentPayment(
    RecordRentPaymentPayload payload,
  ) async {
    lastRecordedRent = payload;
    return FinanceWriteResult(
      paymentId: 501,
      queuedOffline: false,
      message: 'Payment recorded successfully.',
      receiptItem: PaymentLedgerItemDto(
        paymentId: 501,
        receiptNumber: 'RCP-501',
        propertyId: payload.propertyId,
        bookingId: payload.bookingId,
        tenantName: payload.tenantName,
        tenantPhone: payload.tenantPhone,
        roomNumber: payload.roomNumber,
        bedNumber: payload.bedNumber,
        amount: payload.amount,
        paymentMode: payload.paymentMode,
        paymentType: 'Income',
        category: payload.category,
        status: 'Paid',
        transactionRef: payload.transactionRef ?? '',
        paymentDate: payload.paymentDate,
      ),
    );
  }

  @override
  Future<int> replayQueuedExpenses() async => 0;

  @override
  Future<ReversePaymentResultDto> reversePayment(
    ReversePaymentPayload payload,
  ) async {
    lastReversed = payload;
    return ReversePaymentResultDto(
      success: true,
      reversalPaymentId: 601,
      originalPaymentId: payload.paymentId,
      propertyId: payload.propertyId,
      reversedAmount: 9000,
      reason: payload.reason,
    );
  }
}

UserPermissionsSummary _ownerPermissions() => const UserPermissionsSummary(
  userId: 1,
  role: 'Owner',
  isOwner: true,
  subscription: SubscriptionStatusInfo(
    planName: 'Premium',
    planTier: 'PREMIUM',
    isPremium: true,
    enabledFeatures: ['FINANCE_FULL_PNL', 'DATA_EXPORT_ALL'],
  ),
  menuPermissions: [],
  lockedCapabilities: [],
);

UserPermissionsSummary _staffLockedPnlPermissions() =>
    const UserPermissionsSummary(
      userId: 2,
      role: 'Staff',
      isOwner: false,
      subscription: SubscriptionStatusInfo(
        planName: 'Free',
        planTier: 'FREE',
        isPremium: false,
      ),
      menuPermissions: [
        MenuPermissionItem(
          menuKey: 'assets.payments',
          canView: true,
          canCreate: true,
        ),
      ],
      lockedCapabilities: [
        LockedCapabilityItem(
          capability: 'FINANCE_FULL_PNL',
          errorCode: 'PREMIUM_PLAN_REQUIRED',
          reason: 'Upgrade to Premium to view full Profit & Loss analytics.',
          requiredFeature: 'FINANCE_FULL_PNL',
        ),
      ],
    );

void main() {
  testWidgets(
    'Owner sees 4 segmented sections, P&L Hero, chart, and all 8 embedded Reports',
    (tester) async {
      final repo = _FakeFinanceRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            connectivityServiceProvider.overrideWithValue(
              _OnlineConnectivityService(),
            ),
            activePropertyIdProvider.overrideWith(
              (_) => _FixedActivePropertyIdNotifier(7),
            ),
            financeRepositoryProvider.overrideWithValue(repo),
            permissionsProvider.overrideWith((_) async => _ownerPermissions()),
          ],
          child: const MaterialApp(home: FinanceDashboardPage()),
        ),
      );
      await tester.pumpAndSettle();

      // 4 segmented tabs visible
      expect(find.byKey(const Key('finance_segment_overview')), findsOneWidget);
      expect(
        find.byKey(const Key('finance_segment_rentAndDues')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('finance_segment_expenses')), findsOneWidget);
      expect(find.byKey(const Key('finance_segment_reports')), findsOneWidget);

      // P&L Hero & Chart visible for Owner
      expect(find.text('Income vs. Expense'), findsOneWidget);
      expect(find.text('Karthik Rao'), findsOneWidget);

      // Switch to Expenses tab
      await tester.tap(find.byKey(const Key('finance_segment_expenses')));
      await tester.pumpAndSettle();
      expect(find.text('BESCOM Electricity Bill'), findsOneWidget);
      expect(find.text('EB/Electricity'), findsOneWidget);

      // Switch to Reports tab -> all 8 reports embedded
      await tester.tap(find.byKey(const Key('finance_segment_reports')));
      await tester.pumpAndSettle();
      expect(find.text('Revenue Summary'), findsOneWidget);
      expect(find.text('Expense Report'), findsOneWidget);
      expect(find.text('Payment Logs'), findsOneWidget);
      expect(find.text('Outstanding Advance'), findsOneWidget);
      expect(find.text('Occupancy & Active Bookings'), findsOneWidget);
      expect(find.text('Daily Check-in / Check-out'), findsOneWidget);
      expect(find.text('Resident Directory'), findsOneWidget);
      expect(find.text('Security Deposit Report'), findsOneWidget);
    },
  );

  testWidgets(
    'Staff with locked FINANCE_FULL_PNL sees IosPremiumLockBanner on Overview but can collect rent via 1-tap Mark Paid sheet',
    (tester) async {
      final repo = _FakeFinanceRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            connectivityServiceProvider.overrideWithValue(
              _OnlineConnectivityService(),
            ),
            activePropertyIdProvider.overrideWith(
              (_) => _FixedActivePropertyIdNotifier(7),
            ),
            financeRepositoryProvider.overrideWithValue(repo),
            permissionsProvider.overrideWith(
              (_) async => _staffLockedPnlPermissions(),
            ),
          ],
          child: const MaterialApp(home: FinanceDashboardPage()),
        ),
      );
      await tester.pumpAndSettle();

      // P&L locked banner shown
      expect(find.text('Premium Plan Required'), findsOneWidget);
      expect(find.text('Income vs. Expense'), findsNothing);

      // Switch to Rent & Dues -> pending rent is still accessible
      await tester.tap(find.text('Rent & Dues'));
      await tester.pumpAndSettle();
      expect(find.text('Ananya Iyer'), findsOneWidget);
      expect(find.text('Mark Paid'), findsOneWidget);

      // Tap 1-Tap Mark Paid
      await tester.tap(find.text('Mark Paid'));
      await tester.pumpAndSettle();
      expect(find.text('Collect Rent Payment'), findsOneWidget);

      // Confirm payment
      await tester.tap(find.text('Confirm Payment'));
      await tester.pumpAndSettle();

      expect(repo.lastRecordedRent, isNotNull);
      expect(repo.lastRecordedRent!.tenantName, 'Ananya Iyer');
      expect(repo.lastRecordedRent!.amount, 8500);
      expect(repo.lastRecordedRent!.paymentMode, 'UPI');

      // Confirmation view with Branded PDF Receipt & WhatsApp share
      expect(find.text('Payment Recorded'), findsOneWidget);
      expect(find.text('Branded PDF Receipt'), findsOneWidget);
      expect(find.text('Share Receipt on WhatsApp'), findsOneWidget);
    },
  );

  testWidgets(
    'Tapping a settled ledger transaction opens PaymentDetailSheet and supports immutable Credit-Note reversal',
    (tester) async {
      final repo = _FakeFinanceRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            connectivityServiceProvider.overrideWithValue(
              _OnlineConnectivityService(),
            ),
            activePropertyIdProvider.overrideWith(
              (_) => _FixedActivePropertyIdNotifier(7),
            ),
            financeRepositoryProvider.overrideWithValue(repo),
            permissionsProvider.overrideWith((_) async => _ownerPermissions()),
          ],
          child: const MaterialApp(home: FinanceDashboardPage()),
        ),
      );
      await tester.pumpAndSettle();

      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Scroll down to Recent Ledger and tap settled payment row for Karthik Rao
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -320));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Karthik Rao'));
      await tester.pumpAndSettle();

      expect(find.text('PDF Receipt'), findsOneWidget);
      expect(find.text('Reverse Payment (Credit Note)'), findsOneWidget);

      // Reveal reversal form
      await tester.tap(find.text('Reverse Payment (Credit Note)'));
      await tester.pumpAndSettle();

      // Enter mandatory reversal reason
      await tester.enterText(
        find.byType(TextField).first,
        'Duplicate UPI entry',
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -250),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Issue Credit Note'));
      await tester.pumpAndSettle();

      // Confirm native CupertinoAlertDialog
      expect(find.text('Issue Credit Note Reversal?'), findsOneWidget);
      await tester.tap(find.text('Reverse Payment'));
      await tester.pumpAndSettle();

      expect(repo.lastReversed, isNotNull);
      expect(repo.lastReversed!.paymentId, 101);
      expect(repo.lastReversed!.reason, 'Duplicate UPI entry');
      expect(find.text('Download Credit Note PDF'), findsOneWidget);
    },
  );
}
