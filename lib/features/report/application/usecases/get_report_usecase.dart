import 'package:fpdart/fpdart.dart';
import '../../domain/entities/report_registry.dart';
import '../../domain/failures/report_failure.dart';
import '../../domain/filters/report_filter.dart';
import '../../domain/repositories/i_report_repository.dart';

class GetReportUseCase {
  final IReportRepository repository;

  GetReportUseCase(this.repository);

  Future<Either<ReportFailure, dynamic>> execute(ReportType type, ReportFilter filter) async {
    switch (type) {
      case ReportType.paymentLogs:
        return repository.getPaymentLogs(filter);
      case ReportType.expenseReport:
        return repository.getMiscExpenses(filter);
      case ReportType.revenueSummary:
        return repository.getRevenue(filter);
      case ReportType.outstandingAdvance:
        return repository.getOutstandingAdvance(filter);
      case ReportType.activeBookings:
        return repository.getActiveBookings(filter);
      case ReportType.checkinCheckout:
        return repository.getDailyCheckinCheckout(filter);
      case ReportType.occupantsReport:
        return repository.getOccupantsReport(filter);
      case ReportType.securityDepositReport:
        return repository.getSecurityDepositReport(filter);
    }
  }
}
