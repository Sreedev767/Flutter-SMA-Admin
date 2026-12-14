import '../../domain/entities/report_registry.dart';
import '../../domain/filters/report_filter.dart';
import '../../presentation/components/export_service.dart';

class ExportReportUseCase {
  final ExportService exportService;

  ExportReportUseCase(this.exportService);

  Future<String> execute<T>({
    required ReportType reportType,
    required ExportType exportType,
    required List<T> items,
    required ReportFilter filter,
  }) async {
    return exportService.exportReport(
      reportType: reportType,
      exportType: exportType,
      items: items,
      filter: filter,
    );
  }
}
