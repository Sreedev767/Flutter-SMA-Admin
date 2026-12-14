import 'package:fpdart/fpdart.dart';
import '../entities/active_booking.dart';
import '../entities/daily_checkin_checkout.dart';
import '../entities/misc_expense.dart';
import '../entities/occupant_report_item.dart';
import '../entities/outstanding_advance.dart';
import '../entities/payment_log.dart';
import '../entities/report_paginated_result.dart';
import '../entities/revenue_summary.dart';
import '../entities/security_deposit_report_item.dart';
import '../failures/report_failure.dart';
import '../filters/report_filter.dart';

abstract class IReportRepository {
  Future<Either<ReportFailure, ReportPaginatedResult<PaymentLog>>> getPaymentLogs(ReportFilter filter);

  Future<Either<ReportFailure, ReportPaginatedResult<MiscExpense>>> getMiscExpenses(ReportFilter filter);

  Future<Either<ReportFailure, RevenueSummary>> getRevenue(ReportFilter filter);

  Future<Either<ReportFailure, ReportPaginatedResult<OutstandingAdvance>>> getOutstandingAdvance(ReportFilter filter);

  Future<Either<ReportFailure, ReportPaginatedResult<ActiveBooking>>> getActiveBookings(ReportFilter filter);

  Future<Either<ReportFailure, ReportPaginatedResult<DailyCheckinCheckout>>> getDailyCheckinCheckout(ReportFilter filter);

  Future<Either<ReportFailure, ReportPaginatedResult<OccupantReportItem>>> getOccupantsReport(ReportFilter filter);

  Future<Either<ReportFailure, ReportPaginatedResult<SecurityDepositReportItem>>> getSecurityDepositReport(ReportFilter filter);
}
