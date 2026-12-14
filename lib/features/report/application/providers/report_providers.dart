import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../domain/entities/active_booking.dart';
import '../../domain/entities/daily_checkin_checkout.dart';
import '../../domain/entities/misc_expense.dart';
import '../../domain/entities/occupant_report_item.dart';
import '../../domain/entities/outstanding_advance.dart';
import '../../domain/entities/payment_log.dart';
import '../../domain/entities/report_registry.dart';
import '../../domain/entities/revenue_summary.dart';
import '../../domain/entities/security_deposit_report_item.dart';
import '../../domain/repositories/i_report_repository.dart';
import '../../infrastructure/cache/report_cache.dart';
import '../../infrastructure/datasources/report_remote_data_source.dart';
import '../../infrastructure/repositories/report_repository_impl.dart';
import '../../presentation/components/export_service.dart';
import '../notifier/report_notifier.dart';
import '../state/report_state.dart';
import '../usecases/export_report_usecase.dart';
import '../usecases/get_report_usecase.dart';

final reportCacheProvider = Provider<ReportCache>((ref) {
  return ReportCache();
});

final reportRemoteDataSourceProvider = Provider<IReportRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return ReportRemoteDataSource(dio: dio);
});

final reportRepositoryProvider = Provider<IReportRepository>((ref) {
  final remoteDataSource = ref.watch(reportRemoteDataSourceProvider);
  final cache = ref.watch(reportCacheProvider);
  return ReportRepositoryImpl(remoteDataSource: remoteDataSource, cache: cache);
});

final getReportUseCaseProvider = Provider<GetReportUseCase>((ref) {
  final repository = ref.watch(reportRepositoryProvider);
  return GetReportUseCase(repository);
});

final exportServiceProvider = Provider<ExportService>((ref) {
  return ExportService();
});

final exportReportUseCaseProvider = Provider<ExportReportUseCase>((ref) {
  final exportService = ref.watch(exportServiceProvider);
  return ExportReportUseCase(exportService);
});

final currentPropertyIdProvider = Provider<int>((ref) {
  final activePropId = ref.watch(activePropertyIdProvider);
  if (activePropId != null && activePropId > 0) {
    return activePropId;
  }
  final authState = ref.watch(authNotifierProvider);
  final userPropId = authState.user.propertyId;
  if (userPropId > 0) {
    return userPropId;
  }
  return 0; // Explicitly represent missing property identity; no unsafe fallback
});

// Dedicated Notifier Providers for each report page
final paymentLogsNotifierProvider =
    StateNotifierProvider.autoDispose<
      ReportNotifier<PaymentLog>,
      ReportState<PaymentLog>
    >((ref) {
      final getUseCase = ref.watch(getReportUseCaseProvider);
      final exportUseCase = ref.watch(exportReportUseCaseProvider);
      final propertyId = ref.watch(currentPropertyIdProvider);
      return ReportNotifier<PaymentLog>(
        reportType: ReportType.paymentLogs,
        getReportUseCase: getUseCase,
        exportReportUseCase: exportUseCase,
        propertyId: propertyId,
      );
    });

final miscExpensesNotifierProvider =
    StateNotifierProvider.autoDispose<
      ReportNotifier<MiscExpense>,
      ReportState<MiscExpense>
    >((ref) {
      final getUseCase = ref.watch(getReportUseCaseProvider);
      final exportUseCase = ref.watch(exportReportUseCaseProvider);
      final propertyId = ref.watch(currentPropertyIdProvider);
      return ReportNotifier<MiscExpense>(
        reportType: ReportType.expenseReport,
        getReportUseCase: getUseCase,
        exportReportUseCase: exportUseCase,
        propertyId: propertyId,
      );
    });

final revenueSummaryNotifierProvider =
    StateNotifierProvider.autoDispose<
      ReportNotifier<RevenueSummary>,
      ReportState<RevenueSummary>
    >((ref) {
      final getUseCase = ref.watch(getReportUseCaseProvider);
      final exportUseCase = ref.watch(exportReportUseCaseProvider);
      final propertyId = ref.watch(currentPropertyIdProvider);
      return ReportNotifier<RevenueSummary>(
        reportType: ReportType.revenueSummary,
        getReportUseCase: getUseCase,
        exportReportUseCase: exportUseCase,
        propertyId: propertyId,
      );
    });

final outstandingAdvanceNotifierProvider =
    StateNotifierProvider.autoDispose<
      ReportNotifier<OutstandingAdvance>,
      ReportState<OutstandingAdvance>
    >((ref) {
      final getUseCase = ref.watch(getReportUseCaseProvider);
      final exportUseCase = ref.watch(exportReportUseCaseProvider);
      final propertyId = ref.watch(currentPropertyIdProvider);
      return ReportNotifier<OutstandingAdvance>(
        reportType: ReportType.outstandingAdvance,
        getReportUseCase: getUseCase,
        exportReportUseCase: exportUseCase,
        propertyId: propertyId,
      );
    });

final activeBookingsNotifierProvider =
    StateNotifierProvider.autoDispose<
      ReportNotifier<ActiveBooking>,
      ReportState<ActiveBooking>
    >((ref) {
      final getUseCase = ref.watch(getReportUseCaseProvider);
      final exportUseCase = ref.watch(exportReportUseCaseProvider);
      final propertyId = ref.watch(currentPropertyIdProvider);
      return ReportNotifier<ActiveBooking>(
        reportType: ReportType.activeBookings,
        getReportUseCase: getUseCase,
        exportReportUseCase: exportUseCase,
        propertyId: propertyId,
      );
    });

final checkinCheckoutNotifierProvider =
    StateNotifierProvider.autoDispose<
      ReportNotifier<DailyCheckinCheckout>,
      ReportState<DailyCheckinCheckout>
    >((ref) {
      final getUseCase = ref.watch(getReportUseCaseProvider);
      final exportUseCase = ref.watch(exportReportUseCaseProvider);
      final propertyId = ref.watch(currentPropertyIdProvider);
      return ReportNotifier<DailyCheckinCheckout>(
        reportType: ReportType.checkinCheckout,
        getReportUseCase: getUseCase,
        exportReportUseCase: exportUseCase,
        propertyId: propertyId,
      );
    });

final occupantsReportNotifierProvider =
    StateNotifierProvider.autoDispose<
      ReportNotifier<OccupantReportItem>,
      ReportState<OccupantReportItem>
    >((ref) {
      final getUseCase = ref.watch(getReportUseCaseProvider);
      final exportUseCase = ref.watch(exportReportUseCaseProvider);
      final propertyId = ref.watch(currentPropertyIdProvider);
      return ReportNotifier<OccupantReportItem>(
        reportType: ReportType.occupantsReport,
        getReportUseCase: getUseCase,
        exportReportUseCase: exportUseCase,
        propertyId: propertyId,
      );
    });

final securityDepositNotifierProvider =
    StateNotifierProvider.autoDispose<
      ReportNotifier<SecurityDepositReportItem>,
      ReportState<SecurityDepositReportItem>
    >((ref) {
      final getUseCase = ref.watch(getReportUseCaseProvider);
      final exportUseCase = ref.watch(exportReportUseCaseProvider);
      final propertyId = ref.watch(currentPropertyIdProvider);
      return ReportNotifier<SecurityDepositReportItem>(
        reportType: ReportType.securityDepositReport,
        getReportUseCase: getUseCase,
        exportReportUseCase: exportUseCase,
        propertyId: propertyId,
      );
    });

// ---------------------------------------------------------------------------
// Finance dashboard providers
//
// The Finance overview needs totals over the COMPLETE dataset, while the
// detailed report pages page through 20 records at a time. These instances
// reuse the same ReportNotifier / use case / repository / cache, but load the
// whole client-side result in one page so overview totals are never computed
// from a partial page. They are separate instances so the dashboard's date
// range and page size never leak into the detailed report pages.
// ---------------------------------------------------------------------------

/// Page size large enough to cover the full client-side windowed result.
const int financeOverviewPageSize = 100000;

ReportNotifier<T> _buildFinanceOverviewNotifier<T>(Ref ref, ReportType type) {
  return ReportNotifier<T>(
    reportType: type,
    getReportUseCase: ref.watch(getReportUseCaseProvider),
    exportReportUseCase: ref.watch(exportReportUseCaseProvider),
    propertyId: ref.watch(currentPropertyIdProvider),
    pageSize: financeOverviewPageSize,
  );
}

final financeRevenueProvider = StateNotifierProvider.autoDispose<
    ReportNotifier<RevenueSummary>, ReportState<RevenueSummary>>(
  (ref) => _buildFinanceOverviewNotifier<RevenueSummary>(
    ref,
    ReportType.revenueSummary,
  ),
);

final financeExpensesProvider = StateNotifierProvider.autoDispose<
    ReportNotifier<MiscExpense>, ReportState<MiscExpense>>(
  (ref) => _buildFinanceOverviewNotifier<MiscExpense>(
    ref,
    ReportType.expenseReport,
  ),
);

final financePaymentLogsProvider = StateNotifierProvider.autoDispose<
    ReportNotifier<PaymentLog>, ReportState<PaymentLog>>(
  (ref) => _buildFinanceOverviewNotifier<PaymentLog>(
    ref,
    ReportType.paymentLogs,
  ),
);

final financeOutstandingAdvanceProvider = StateNotifierProvider.autoDispose<
    ReportNotifier<OutstandingAdvance>, ReportState<OutstandingAdvance>>(
  (ref) => _buildFinanceOverviewNotifier<OutstandingAdvance>(
    ref,
    ReportType.outstandingAdvance,
  ),
);

final financeSecurityDepositProvider = StateNotifierProvider.autoDispose<
    ReportNotifier<SecurityDepositReportItem>,
    ReportState<SecurityDepositReportItem>>(
  (ref) => _buildFinanceOverviewNotifier<SecurityDepositReportItem>(
    ref,
    ReportType.securityDepositReport,
  ),
);
