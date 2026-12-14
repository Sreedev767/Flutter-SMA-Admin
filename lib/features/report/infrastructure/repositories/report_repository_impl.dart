import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import '../../domain/entities/active_booking.dart';
import '../../domain/entities/daily_checkin_checkout.dart';
import '../../domain/entities/misc_expense.dart';
import '../../domain/entities/occupant_report_item.dart';
import '../../domain/entities/outstanding_advance.dart';
import '../../domain/entities/payment_log.dart';
import '../../domain/entities/report_paginated_result.dart';
import '../../domain/entities/report_registry.dart';
import '../../domain/entities/revenue_summary.dart';
import '../../domain/entities/security_deposit_report_item.dart';
import '../../domain/failures/report_failure.dart';
import '../../domain/filters/report_filter.dart';
import '../../domain/repositories/i_report_repository.dart';
import '../cache/report_cache.dart';
import '../datasources/report_remote_data_source.dart';
import '../mappers/report_mappers.dart';

class ReportRepositoryImpl implements IReportRepository {
  final IReportRemoteDataSource remoteDataSource;
  final ReportCache cache;

  ReportRepositoryImpl({
    required this.remoteDataSource,
    required this.cache,
  });

  ReportFailure _handleError(dynamic error) {
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.connectionError) {
        return const NetworkFailure();
      }
      final statusCode = error.response?.statusCode;
      if (statusCode == 401 || statusCode == 403) {
        return const UnauthorizedFailure();
      }
      if (statusCode == 400 || statusCode == 422) {
        return const ValidationFailure();
      }
      final serverMsg = error.response?.data is Map && (error.response?.data as Map).containsKey('message')
          ? (error.response?.data as Map)['message'].toString()
          : error.message ?? 'Server error occurred.';
      return ServerFailure(serverMsg, statusCode);
    }
    return UnknownFailure(error.toString());
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  @override
  Future<Either<ReportFailure, ReportPaginatedResult<PaymentLog>>> getPaymentLogs(ReportFilter filter) async {
    try {
      final cached = cache.get<ReportPaginatedResult<PaymentLog>>(ReportType.paymentLogs, filter.cacheKey);
      if (cached != null) return Right(cached);

      final dtos = await remoteDataSource.getPaymentLogs(
        propertyId: filter.propertyId,
      );

      var items = dtos.map((d) => ReportMappers.mapPaymentLog(d)).toList();

      if (filter.fromDate != null || filter.toDate != null) {
        final start = filter.fromDate != null
            ? DateTime(filter.fromDate!.year, filter.fromDate!.month, filter.fromDate!.day, 0, 0, 0)
            : null;
        final end = filter.toDate != null
            ? DateTime(filter.toDate!.year, filter.toDate!.month, filter.toDate!.day, 23, 59, 59, 999)
            : null;

        items = items.where((i) {
          if (i.paidOn == null) return false;
          if (start != null && i.paidOn!.isBefore(start)) return false;
          if (end != null && i.paidOn!.isAfter(end)) return false;
          return true;
        }).toList();
      }

      if (filter.search.isNotEmpty) {
        final query = filter.search.toLowerCase();
        items = items
            .where((i) =>
                (i.paymentMode?.toLowerCase().contains(query) ?? false) ||
                (i.paymentStatus.toLowerCase().contains(query)) ||
                (i.transactionRef?.toLowerCase().contains(query) ?? false) ||
                (i.remarks?.toLowerCase().contains(query) ?? false) ||
                (i.bookingId != null && i.bookingId.toString().contains(query)) ||
                i.paymentLogId.toString().contains(query))
            .toList();
      }

      final result = ReportPaginatedResult.fromList(items, filter.page, filter.pageSize);
      cache.put(ReportType.paymentLogs, filter.cacheKey, result);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<ReportFailure, ReportPaginatedResult<MiscExpense>>> getMiscExpenses(ReportFilter filter) async {
    try {
      final cached = cache.get<ReportPaginatedResult<MiscExpense>>(ReportType.expenseReport, filter.cacheKey);
      if (cached != null) return Right(cached);

      final dtos = await remoteDataSource.getMiscExpenses(
        propertyId: filter.propertyId,
        startDate: filter.fromDate != null ? _formatDate(filter.fromDate) : null,
        endDate: filter.toDate != null ? _formatDate(filter.toDate) : null,
      );

      var items = dtos.map((d) => ReportMappers.mapMiscExpense(d)).toList();

      if (filter.search.isNotEmpty) {
        final query = filter.search.toLowerCase();
        items = items
            .where((i) =>
                i.category.toLowerCase().contains(query) ||
                (i.description?.toLowerCase().contains(query) ?? false) ||
                (i.paymentMode?.toLowerCase().contains(query) ?? false) ||
                (i.referenceNo?.toLowerCase().contains(query) ?? false))
            .toList();
      }

      final result = ReportPaginatedResult.fromList(items, filter.page, filter.pageSize);
      cache.put(ReportType.expenseReport, filter.cacheKey, result);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<ReportFailure, RevenueSummary>> getRevenue(ReportFilter filter) async {
    try {
      final cached = cache.get<RevenueSummary>(ReportType.revenueSummary, filter.cacheKey);
      if (cached != null) return Right(cached);

      final dto = await remoteDataSource.getRevenue(
        propertyId: filter.propertyId,
        startDate: filter.fromDate != null ? _formatDate(filter.fromDate) : null,
        endDate: filter.toDate != null ? _formatDate(filter.toDate) : null,
      );

      final result = ReportMappers.mapRevenueSummary(dto);
      cache.put(ReportType.revenueSummary, filter.cacheKey, result);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<ReportFailure, ReportPaginatedResult<OutstandingAdvance>>> getOutstandingAdvance(ReportFilter filter) async {
    try {
      final cached = cache.get<ReportPaginatedResult<OutstandingAdvance>>(ReportType.outstandingAdvance, filter.cacheKey);
      if (cached != null) return Right(cached);

      final dtos = await remoteDataSource.getOutstandingAdvance(
        propertyId: filter.propertyId,
      );

      var items = dtos.map((d) => ReportMappers.mapOutstandingAdvance(d)).toList();

      if (filter.search.isNotEmpty) {
        final query = filter.search.toLowerCase();
        items = items.where((i) => i.bookingId.toString().contains(query)).toList();
      }

      final result = ReportPaginatedResult.fromList(items, filter.page, filter.pageSize);
      cache.put(ReportType.outstandingAdvance, filter.cacheKey, result);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<ReportFailure, ReportPaginatedResult<ActiveBooking>>> getActiveBookings(ReportFilter filter) async {
    try {
      final cached = cache.get<ReportPaginatedResult<ActiveBooking>>(ReportType.activeBookings, filter.cacheKey);
      if (cached != null) return Right(cached);

      final dtos = await remoteDataSource.getActiveBookings(
        propertyId: filter.propertyId,
      );

      var items = dtos.map((d) => ReportMappers.mapActiveBooking(d)).toList();

      if (filter.search.isNotEmpty) {
        final query = filter.search.toLowerCase();
        items = items
            .where((i) =>
                i.propertyName.toLowerCase().contains(query) ||
                (i.roomNumber?.toLowerCase().contains(query) ?? false) ||
                i.bookingStatus.toLowerCase().contains(query) ||
                (i.occupants?.toLowerCase().contains(query) ?? false) ||
                i.bookingId.toString().contains(query))
            .toList();
      }

      final result = ReportPaginatedResult.fromList(items, filter.page, filter.pageSize);
      cache.put(ReportType.activeBookings, filter.cacheKey, result);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<ReportFailure, ReportPaginatedResult<DailyCheckinCheckout>>> getDailyCheckinCheckout(ReportFilter filter) async {
    try {
      final cached = cache.get<ReportPaginatedResult<DailyCheckinCheckout>>(ReportType.checkinCheckout, filter.cacheKey);
      if (cached != null) return Right(cached);

      final dtos = await remoteDataSource.getDailyCheckinCheckout(
        propertyId: filter.propertyId,
        targetDate: filter.fromDate != null ? _formatDate(filter.fromDate) : null,
        startDate: filter.fromDate != null ? _formatDate(filter.fromDate) : null,
        endDate: filter.toDate != null ? _formatDate(filter.toDate) : null,
      );

      var items = dtos.map((d) => ReportMappers.mapDailyCheckinCheckout(d)).toList();

      if (filter.search.isNotEmpty) {
        final query = filter.search.toLowerCase();
        items = items
            .where((i) =>
                i.propertyName.toLowerCase().contains(query) ||
                (i.roomNumber?.toLowerCase().contains(query) ?? false) ||
                i.bookingStatus.toLowerCase().contains(query) ||
                (i.occupants?.toLowerCase().contains(query) ?? false) ||
                i.bookingId.toString().contains(query))
            .toList();
      }

      final result = ReportPaginatedResult.fromList(items, filter.page, filter.pageSize);
      cache.put(ReportType.checkinCheckout, filter.cacheKey, result);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<ReportFailure, ReportPaginatedResult<OccupantReportItem>>> getOccupantsReport(ReportFilter filter) async {
    try {
      final cached = cache.get<ReportPaginatedResult<OccupantReportItem>>(ReportType.occupantsReport, filter.cacheKey);
      if (cached != null) return Right(cached);

      final dtos = await remoteDataSource.getOccupantsReport(
        propertyId: filter.propertyId,
      );

      var items = dtos.map((d) => ReportMappers.mapOccupantReportItem(d)).toList();

      if (filter.search.isNotEmpty) {
        final query = filter.search.toLowerCase();
        items = items
            .where((i) =>
                i.fullName.toLowerCase().contains(query) ||
                (i.mobile?.toLowerCase().contains(query) ?? false) ||
                (i.email?.toLowerCase().contains(query) ?? false) ||
                (i.roomNumber?.toLowerCase().contains(query) ?? false) ||
                (i.govtIdType?.toLowerCase().contains(query) ?? false))
            .toList();
      }

      final result = ReportPaginatedResult.fromList(items, filter.page, filter.pageSize);
      cache.put(ReportType.occupantsReport, filter.cacheKey, result);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<ReportFailure, ReportPaginatedResult<SecurityDepositReportItem>>> getSecurityDepositReport(ReportFilter filter) async {
    try {
      final cached = cache.get<ReportPaginatedResult<SecurityDepositReportItem>>(ReportType.securityDepositReport, filter.cacheKey);
      if (cached != null) return Right(cached);

      final dtos = await remoteDataSource.getSecurityDepositReport(
        propertyId: filter.propertyId,
        checkInFrom: filter.fromDate != null ? _formatDate(filter.fromDate) : null,
        checkInTo: filter.toDate != null ? _formatDate(filter.toDate) : null,
      );

      var items = dtos.map((d) => ReportMappers.mapSecurityDepositReportItem(d)).toList();

      if (filter.search.isNotEmpty) {
        final query = filter.search.toLowerCase();
        items = items
            .where((i) =>
                i.fullName.toLowerCase().contains(query) ||
                (i.bookingCode?.toLowerCase().contains(query) ?? false) ||
                (i.roomNumber?.toLowerCase().contains(query) ?? false) ||
                (i.mobile?.toLowerCase().contains(query) ?? false) ||
                (i.refundStatus?.toLowerCase().contains(query) ?? false))
            .toList();
      }

      final result = ReportPaginatedResult.fromList(items, filter.page, filter.pageSize);
      cache.put(ReportType.securityDepositReport, filter.cacheKey, result);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }
}
