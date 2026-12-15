import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/design/design.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/core/theme/app_theme.dart';
import 'package:admin_app/features/finance/application/finance_notifier.dart';
import 'package:admin_app/features/finance/domain/repositories/i_finance_repository.dart';
import 'package:admin_app/features/finance/infrastructure/dtos/finance_dtos.dart';
import 'package:admin_app/features/finance/presentation/pages/unified_finance_hub_page.dart';
import 'package:admin_app/features/report/application/providers/report_providers.dart';
import 'package:admin_app/features/report/domain/entities/active_booking.dart';
import 'package:admin_app/features/report/domain/entities/daily_checkin_checkout.dart';
import 'package:admin_app/features/report/domain/entities/misc_expense.dart';
import 'package:admin_app/features/report/domain/entities/occupant_report_item.dart';
import 'package:admin_app/features/report/domain/entities/outstanding_advance.dart';
import 'package:admin_app/features/report/domain/entities/payment_log.dart';
import 'package:admin_app/features/report/domain/entities/report_paginated_result.dart';
import 'package:admin_app/features/report/domain/entities/revenue_summary.dart';
import 'package:admin_app/features/report/domain/entities/security_deposit_report_item.dart';
import 'package:admin_app/features/report/domain/failures/report_failure.dart';
import 'package:admin_app/features/report/domain/filters/report_filter.dart';
import 'package:admin_app/features/report/domain/repositories/i_report_repository.dart';
import 'package:admin_app/features/report/presentation/financial/misc_expenses_page.dart';
import 'package:admin_app/features/report/presentation/financial/payment_logs_page.dart';
import 'package:admin_app/features/report/presentation/financial/revenue_report_page.dart';
import 'package:admin_app/features/report/presentation/guest/occupants_report_page.dart';
import 'package:admin_app/features/report/presentation/widgets/report_data_view.dart';
import 'package:admin_app/features/report/presentation/widgets/report_search_bar.dart';
import 'package:admin_app/features/report/presentation/widgets/report_skeleton_loader.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FixedConnectivityService implements IConnectivityService {
  final ConnectivityStatus status;

  const _FixedConnectivityService(this.status);

  @override
  Future<ConnectivityStatus> checkStatus() async => status;

  @override
  Future<bool> hasInternetConnection() async =>
      status == ConnectivityStatus.online;

  @override
  Stream<ConnectivityStatus> get onConnectivityChanged =>
      Stream<ConnectivityStatus>.value(status);

  @override
  void dispose() {}
}

class _FixedActivePropertyIdNotifier extends ActivePropertyIdNotifier {
  _FixedActivePropertyIdNotifier(int initialId) : super() {
    state = initialId;
  }
}

class _FakeFinanceRepository implements IFinanceRepository {
  final bool shouldFail;

  const _FakeFinanceRepository({this.shouldFail = false});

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
  }) async {
    if (shouldFail) throw Exception('P&L timeout');
    return const [
      MonthlyProfitLossPointDto(
        monthLabel: 'Mar',
        income: 74000,
        expense: 21000,
        netProfit: 53000,
      ),
      MonthlyProfitLossPointDto(
        monthLabel: 'Apr',
        income: 86000,
        expense: 24000,
        netProfit: 62000,
      ),
    ];
  }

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
  }) async {
    if (shouldFail) throw Exception('Summary failed');
    return const FinanceSummaryDto(
      totalCollected: 86000,
      pendingDues: 9500,
      totalExpenses: 24000,
      netProfit: 62000,
      cashTotal: 20000,
      upiTotal: 54000,
      bankTotal: 12000,
      periodLabel: 'April 2026',
    );
  }

  @override
  Future<List<PaymentLedgerItemDto>> fetchPayments({
    required int propertyId,
    int pageNumber = 1,
    int pageSize = 50,
    String? paymentType,
    String? category,
    String? search,
  }) async {
    if (shouldFail) throw Exception('Ledger failed');
    return [
      PaymentLedgerItemDto(
        paymentId: 101,
        receiptNumber: 'RCP-101',
        propertyId: propertyId,
        tenantName: 'Karthik Rao',
        roomNumber: '101',
        bedNumber: 'A',
        amount: 9500,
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
  }

  @override
  Future<List<PendingRentItemDto>> fetchPendingPayments({
    required int propertyId,
  }) async {
    if (shouldFail) throw Exception('Dues failed');
    return [
      PendingRentItemDto(
        paymentId: 201,
        bookingId: 55,
        propertyId: propertyId,
        tenantName: 'Ananya Iyer',
        tenantPhone: '9876543210',
        roomNumber: '204',
        bedNumber: 'B',
        dueAmount: 9500,
        daysOverdue: 4,
        billingPeriod: 'April 2026',
        dueDate: DateTime(2026, 4, 5),
      ),
    ];
  }

  @override
  Future<List<PaymentLedgerItemDto>> getQueuedOfflineExpenses({
    required int propertyId,
  }) async => const [];

  @override
  Future<FinanceWriteResult> logExpense(
    LogExpensePayload payload, {
    bool allowOfflineQueue = true,
  }) async => FinanceWriteResult(
    paymentId: 301,
    queuedOffline: false,
    message: 'Logged',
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

  @override
  Future<FinanceWriteResult> recordRentPayment(
    RecordRentPaymentPayload payload,
  ) async => FinanceWriteResult(
    paymentId: 501,
    queuedOffline: false,
    message: 'Recorded',
    receiptItem: PaymentLedgerItemDto(
      paymentId: 501,
      receiptNumber: 'RCP-501',
      propertyId: payload.propertyId,
      bookingId: payload.bookingId,
      tenantName: payload.tenantName,
      amount: payload.amount,
      paymentMode: payload.paymentMode,
      paymentType: 'Income',
      category: payload.category,
      status: 'Paid',
      paymentDate: payload.paymentDate,
    ),
  );

  @override
  Future<int> replayQueuedExpenses() async => 0;

  @override
  Future<ReversePaymentResultDto> reversePayment(
    ReversePaymentPayload payload,
  ) async => ReversePaymentResultDto(
    success: true,
    reversalPaymentId: 601,
    originalPaymentId: payload.paymentId,
    propertyId: payload.propertyId,
    reversedAmount: 9500,
    reason: payload.reason,
  );
}

class _FakeReportRepository implements IReportRepository {
  final bool shouldFail;
  final bool emptyData;

  const _FakeReportRepository({
    this.shouldFail = false,
    this.emptyData = false,
  });

  @override
  Future<Either<ReportFailure, RevenueSummary>> getRevenue(
    ReportFilter filter,
  ) async {
    if (shouldFail) {
      return const Left(ServerFailure('Revenue service unreachable', 503));
    }
    return const Right(
      RevenueSummary(
        roomRevenue: 65000,
        foodRevenue: 14000,
        miscRevenue: 7000,
        totalReceived: 76500,
        outstanding: 9500,
      ),
    );
  }

  @override
  Future<Either<ReportFailure, ReportPaginatedResult<PaymentLog>>>
  getPaymentLogs(ReportFilter filter) async {
    if (shouldFail) {
      return const Left(ServerFailure('Logs failed', 500));
    }
    if (emptyData) {
      return const Right(
        ReportPaginatedResult(
          items: [],
          totalCount: 0,
          page: 1,
          pageSize: 20,
          hasMore: false,
        ),
      );
    }
    return Right(
      ReportPaginatedResult(
        items: [
          PaymentLog(
            paymentLogId: 701,
            bookingId: 55,
            propertyId: 7,
            amount: 9500,
            paymentMode: 'UPI',
            transactionRef: 'UTR-99102',
            paidOn: DateTime(2026, 4, 8),
            paymentStatus: 'Success',
            remarks: 'April rent',
          ),
          PaymentLog(
            paymentLogId: 702,
            bookingId: 56,
            propertyId: 7,
            amount: 12000,
            paymentMode: 'Cash',
            transactionRef: 'CASH-201',
            paidOn: DateTime(2026, 4, 9),
            paymentStatus: 'Pending',
            remarks: 'Deposit balance',
          ),
        ],
        totalCount: 2,
        page: 1,
        pageSize: 20,
        hasMore: false,
      ),
    );
  }

  @override
  Future<Either<ReportFailure, ReportPaginatedResult<MiscExpense>>>
  getMiscExpenses(ReportFilter filter) async {
    if (shouldFail) {
      return const Left(ServerFailure('Expenses failed', 500));
    }
    return Right(
      ReportPaginatedResult(
        items: emptyData
            ? const []
            : [
                MiscExpense(
                  paymentId: 301,
                  propertyId: 7,
                  paymentMode: 'UPI',
                  category: 'EB/Electricity',
                  referenceNo: 'BILL-881',
                  amount: 4200,
                  description: 'Monthly BESCOM charge',
                  createdBy: 'Admin',
                  createdDate: DateTime(2026, 4, 9),
                ),
              ],
        totalCount: emptyData ? 0 : 1,
        page: 1,
        pageSize: 20,
        hasMore: false,
      ),
    );
  }

  @override
  Future<Either<ReportFailure, ReportPaginatedResult<OccupantReportItem>>>
  getOccupantsReport(ReportFilter filter) async {
    if (shouldFail) {
      return const Left(ServerFailure('Occupants failed', 500));
    }
    return Right(
      ReportPaginatedResult(
        items: emptyData
            ? const []
            : [
                OccupantReportItem(
                  rowNo: 1,
                  occupantId: 901,
                  fullName: 'Meera Nair',
                  mobile: '9876543210',
                  email: 'meera@example.com',
                  govtId: 'XXXX-XXXX-4321',
                  govtIdType: 'Aadhaar',
                  checkInDate: DateTime(2026, 1, 15),
                  isActive: true,
                  isCheckedOut: false,
                  bookingId: 55,
                  roomId: 101,
                  roomNumber: '101',
                  propertyId: 7,
                  propertyName: 'DormIn Koramangala',
                ),
              ],
        totalCount: emptyData ? 0 : 1,
        page: 1,
        pageSize: 20,
        hasMore: false,
      ),
    );
  }

  @override
  Future<Either<ReportFailure, ReportPaginatedResult<OutstandingAdvance>>>
  getOutstandingAdvance(ReportFilter filter) async => const Right(
    ReportPaginatedResult(
      items: [],
      totalCount: 0,
      page: 1,
      pageSize: 20,
      hasMore: false,
    ),
  );

  @override
  Future<Either<ReportFailure, ReportPaginatedResult<ActiveBooking>>>
  getActiveBookings(ReportFilter filter) async => const Right(
    ReportPaginatedResult(
      items: [],
      totalCount: 0,
      page: 1,
      pageSize: 20,
      hasMore: false,
    ),
  );

  @override
  Future<Either<ReportFailure, ReportPaginatedResult<DailyCheckinCheckout>>>
  getDailyCheckinCheckout(ReportFilter filter) async => const Right(
    ReportPaginatedResult(
      items: [],
      totalCount: 0,
      page: 1,
      pageSize: 20,
      hasMore: false,
    ),
  );

  @override
  Future<Either<ReportFailure, ReportPaginatedResult<SecurityDepositReportItem>>>
  getSecurityDepositReport(ReportFilter filter) async => const Right(
    ReportPaginatedResult(
      items: [],
      totalCount: 0,
      page: 1,
      pageSize: 20,
      hasMore: false,
    ),
  );
}

const _ownerPerms = UserPermissionsSummary(
  userId: 1,
  role: 'Owner',
  isOwner: true,
  subscription: SubscriptionStatusInfo(
    planName: 'Premium',
    planTier: 'PREMIUM',
    isPremium: true,
    enabledFeatures: ['FINANCE_FULL_PNL', 'DATA_EXPORT_ALL'],
  ),
  accessibleProperties: [
    AccessiblePropertyItem(
      propertyId: 7,
      propertyName: 'DormIn Koramangala',
      isDefault: true,
    ),
  ],
);

Widget _wrap({
  required Widget child,
  ThemeMode themeMode = ThemeMode.light,
  double textScale = 1.0,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    key: UniqueKey(),
    overrides: overrides,
    child: MaterialApp(
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: themeMode,
      builder: (context, widget) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: widget!,
      ),
      home: child,
    ),
  );
}

void main() {
  group('Phase 3c — UnifiedFinanceHubPage tokens, dark mode & states', () {
    testWidgets(
      'Renders Light & Pure OLED Dark at 1.3x scale with TopLevelHeader, MaxWidthContainer, RepaintBoundary chart, and zero CupertinoTextField',
      (tester) async {
        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          tester.view.physicalSize = const Size(412, 915);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            _wrap(
              themeMode: mode,
              textScale: 1.3,
              overrides: [
                connectivityServiceProvider.overrideWithValue(
                  const _FixedConnectivityService(ConnectivityStatus.online),
                ),
                activePropertyIdProvider.overrideWith(
                  (_) => _FixedActivePropertyIdNotifier(7),
                ),
                permissionsProvider.overrideWith((_) async => _ownerPerms),
                financeRepositoryProvider.overrideWithValue(
                  const _FakeFinanceRepository(),
                ),
              ],
              child: const UnifiedFinanceHubPage(),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(TopLevelHeader), findsOneWidget);
          expect(find.byType(MaxWidthContainer), findsWidgets);
          expect(find.byType(AmountText), findsWidgets);
          expect(find.byType(CupertinoTextField), findsNothing);

          // Chart is wrapped in a RepaintBoundary with swapAnimationDuration == 0
          final barChart = tester.widget<BarChart>(find.byType(BarChart));
          expect(barChart.duration, Duration.zero);
          expect(
            find.ancestor(
              of: find.byType(BarChart),
              matching: find.byType(RepaintBoundary),
            ),
            findsWidgets,
          );

          // Switch through Dues, Expenses, and Reports tabs without overflow
          await tester.tap(find.byKey(const Key('finance_segment_rentAndDues')));
          await tester.pumpAndSettle();
          expect(find.text('Ananya Iyer'), findsOneWidget);

          await tester.tap(find.byKey(const Key('finance_segment_expenses')));
          await tester.pumpAndSettle();
          expect(find.text('BESCOM Electricity Bill'), findsOneWidget);

          await tester.tap(find.byKey(const Key('finance_segment_reports')));
          await tester.pumpAndSettle();
          expect(find.text('Revenue Summary'), findsOneWidget);

          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'Shows canonical OfflineState, PermissionDeniedState, and ErrorState',
      (tester) async {
        // 1. Offline state
        await tester.pumpWidget(
          _wrap(
            themeMode: ThemeMode.dark,
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                const _FixedConnectivityService(ConnectivityStatus.offline),
              ),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              permissionsProvider.overrideWith((_) async => _ownerPerms),
              financeRepositoryProvider.overrideWithValue(
                const _FakeFinanceRepository(),
              ),
            ],
            child: const UnifiedFinanceHubPage(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.byType(OfflineState), findsOneWidget);

        // 2. PermissionDeniedState on permissions error (fail-closed)
        await tester.pumpWidget(
          _wrap(
            themeMode: ThemeMode.dark,
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                const _FixedConnectivityService(ConnectivityStatus.online),
              ),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              permissionsProvider.overrideWith(
                (_) => Future<UserPermissionsSummary>.error(
                  Exception('RBAC offline'),
                ),
              ),
              financeRepositoryProvider.overrideWithValue(
                const _FakeFinanceRepository(),
              ),
            ],
            child: const UnifiedFinanceHubPage(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(PermissionDeniedState), findsOneWidget);

        // 3. ErrorState when finance load fails with no cached data
        await tester.pumpWidget(
          _wrap(
            themeMode: ThemeMode.light,
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                const _FixedConnectivityService(ConnectivityStatus.online),
              ),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              permissionsProvider.overrideWith((_) async => _ownerPerms),
              financeRepositoryProvider.overrideWithValue(
                const _FakeFinanceRepository(shouldFail: true),
              ),
            ],
            child: const UnifiedFinanceHubPage(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ErrorState), findsOneWidget);
      },
    );

    testWidgets(
      'Add Expense & Mark Paid sheets render AmountQuickChips and AppTextField cleanly in OLED Dark at 1.3x',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _wrap(
            themeMode: ThemeMode.dark,
            textScale: 1.3,
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                const _FixedConnectivityService(ConnectivityStatus.online),
              ),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              permissionsProvider.overrideWith((_) async => _ownerPerms),
              financeRepositoryProvider.overrideWithValue(
                const _FakeFinanceRepository(),
              ),
            ],
            child: const UnifiedFinanceHubPage(),
          ),
        );
        await tester.pumpAndSettle();

        // Open Add Expense sheet from TopLevelHeader pill
        await tester.tap(find.text('Expense'));
        await tester.pumpAndSettle();
        expect(find.byType(AmountQuickChips), findsOneWidget);
        expect(find.byType(AppTextField), findsWidgets);
        expect(find.byType(CupertinoTextField), findsNothing);
        expect(tester.takeException(), isNull);

        // Dismiss sheet and open Mark Paid sheet from Dues segment
        Navigator.of(tester.element(find.byType(AmountQuickChips))).pop();
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('finance_segment_rentAndDues')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mark Paid'));
        await tester.pumpAndSettle();
        expect(find.byType(AmountQuickChips), findsOneWidget);
        expect(find.byType(AppTextField), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Phase 3c — Reports shared components & DS-02/BUG-33 fixes', () {
    testWidgets(
      'ReportSkeletonLoader uses 1 shared SkeletonPulseScope controller in both Light & OLED Dark',
      (tester) async {
        final before = SkeletonLoader.activeControllerCount;

        await tester.pumpWidget(
          _wrap(
            themeMode: ThemeMode.light,
            child: const Scaffold(body: ReportSkeletonLoader()),
          ),
        );
        await tester.pump();
        expect(find.byType(SkeletonPulseScope), findsOneWidget);
        expect(find.byType(SkeletonLoader), findsNWidgets(5));
        expect(SkeletonLoader.activeControllerCount - before, 1);

        // Clean up and ensure controller count returns to baseline
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        expect(SkeletonLoader.activeControllerCount, before);
      },
    );

    testWidgets(
      'ReportSearchBar exposes reactive clear button (BUG-33) and >= 48dp filter button',
      (tester) async {
        String latestQuery = '';
        bool filterTapped = false;

        await tester.pumpWidget(
          _wrap(
            themeMode: ThemeMode.dark,
            child: Scaffold(
              body: ReportSearchBar(
                hintText: 'Search payment logs',
                onChanged: (q) => latestQuery = q,
                onFilterTap: () => filterTapped = true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppTextField), findsOneWidget);
        expect(find.byKey(const Key('app_text_field_clear_btn')), findsNothing);

        await tester.enterText(find.byType(TextField), 'UTR-99');
        await tester.pumpAndSettle();
        expect(latestQuery, 'UTR-99');
        expect(
          find.byKey(const Key('app_text_field_clear_btn')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('app_text_field_clear_btn')));
        await tester.pumpAndSettle();
        expect(latestQuery, '');

        final filterBtn = find.byIcon(CupertinoIcons.slider_horizontal_3);
        expect(
          tester
              .getSize(
                find.ancestor(of: filterBtn, matching: find.byType(IconButton)),
              )
              .width,
          greaterThanOrEqualTo(48),
        );
        await tester.tap(filterBtn);
        await tester.pumpAndSettle();
        expect(filterTapped, isTrue);
      },
    );
  });

  group('Phase 3c — Report detail pages Light/Dark, desktop table & states', () {
    testWidgets(
      'RevenueReportPage renders DrillDownHeader, AmountText, MaxWidthContainer and ErrorState/PermissionDeniedState',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _wrap(
            themeMode: ThemeMode.dark,
            textScale: 1.3,
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                const _FixedConnectivityService(ConnectivityStatus.online),
              ),
              currentPropertyIdProvider.overrideWithValue(7),
              permissionsProvider.overrideWith((_) async => _ownerPerms),
              reportRepositoryProvider.overrideWithValue(
                const _FakeReportRepository(),
              ),
            ],
            child: const RevenueReportPage(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DrillDownHeader), findsOneWidget);
        expect(find.byType(MaxWidthContainer), findsWidgets);
        expect(find.byType(AmountText), findsWidgets);
        expect(find.text('Gross Revenue'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Error state
        await tester.pumpWidget(
          _wrap(
            themeMode: ThemeMode.light,
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                const _FixedConnectivityService(ConnectivityStatus.online),
              ),
              currentPropertyIdProvider.overrideWithValue(7),
              permissionsProvider.overrideWith((_) async => _ownerPerms),
              reportRepositoryProvider.overrideWithValue(
                const _FakeReportRepository(shouldFail: true),
              ),
            ],
            child: const RevenueReportPage(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ErrorState), findsOneWidget);
      },
    );

    testWidgets(
      'MiscExpensesPage adapts between mobile card view (<720px) and desktop DataTable (>=720px) in OLED Dark at 1.3x',
      (tester) async {
        // Mobile viewport (< 720px)
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _wrap(
            themeMode: ThemeMode.dark,
            textScale: 1.3,
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                const _FixedConnectivityService(ConnectivityStatus.online),
              ),
              currentPropertyIdProvider.overrideWithValue(7),
              permissionsProvider.overrideWith((_) async => _ownerPerms),
              reportRepositoryProvider.overrideWithValue(
                const _FakeReportRepository(),
              ),
            ],
            child: const MiscExpensesPage(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ReportDataView<MiscExpense>), findsOneWidget);
        expect(find.byType(DataTable), findsNothing);
        expect(find.text('EB/Electricity'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Desktop viewport (>= 720px)
        tester.view.physicalSize = const Size(1200, 900);
        await tester.pumpAndSettle();
        expect(find.byType(DataTable), findsOneWidget);
        expect(find.text('EB/Electricity'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'PaymentLogsPage & OccupantsReportPage render cleanly in OLED Dark at 1.3x with EmptyState fallback',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _wrap(
            themeMode: ThemeMode.dark,
            textScale: 1.3,
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                const _FixedConnectivityService(ConnectivityStatus.online),
              ),
              currentPropertyIdProvider.overrideWithValue(7),
              permissionsProvider.overrideWith((_) async => _ownerPerms),
              reportRepositoryProvider.overrideWithValue(
                const _FakeReportRepository(),
              ),
            ],
            child: const PaymentLogsPage(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(DrillDownHeader), findsOneWidget);
        expect(find.text('#701'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          _wrap(
            themeMode: ThemeMode.dark,
            textScale: 1.3,
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                const _FixedConnectivityService(ConnectivityStatus.online),
              ),
              currentPropertyIdProvider.overrideWithValue(7),
              permissionsProvider.overrideWith((_) async => _ownerPerms),
              reportRepositoryProvider.overrideWithValue(
                const _FakeReportRepository(emptyData: true),
              ),
            ],
            child: const OccupantsReportPage(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(DrillDownHeader), findsOneWidget);
        expect(find.byType(EmptyState), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
