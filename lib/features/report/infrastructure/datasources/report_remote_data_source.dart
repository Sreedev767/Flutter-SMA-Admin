import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../../core/network/sp_result_parser.dart';
import '../dto/active_booking_dto.dart';
import '../dto/daily_checkin_checkout_dto.dart';
import '../dto/misc_expense_dto.dart';
import '../dto/occupant_report_item_dto.dart';
import '../dto/outstanding_advance_dto.dart';
import '../dto/payment_log_dto.dart';
import '../dto/revenue_summary_dto.dart';
import '../dto/security_deposit_report_item_dto.dart';

abstract class IReportRemoteDataSource {
  Future<List<PaymentLogDto>> getPaymentLogs({
    required int propertyId,
    int? bookingId,
  });

  Future<List<MiscExpenseDto>> getMiscExpenses({
    required int propertyId,
    int? bookingId,
    String? startDate,
    String? endDate,
  });

  Future<RevenueSummaryDto> getRevenue({
    required int propertyId,
    String? startDate,
    String? endDate,
  });

  Future<List<OutstandingAdvanceDto>> getOutstandingAdvance({
    required int propertyId,
    int? bookingId,
  });

  Future<List<ActiveBookingDto>> getActiveBookings({
    required int propertyId,
  });

  Future<List<DailyCheckinCheckoutDto>> getDailyCheckinCheckout({
    required int propertyId,
    int? roomId,
    String? targetDate,
    String? startDate,
    String? endDate,
    String? bookingStatus,
  });

  Future<List<OccupantReportItemDto>> getOccupantsReport({
    required int propertyId,
    int? bookingId,
    bool? isCheckedOut,
  });

  Future<List<SecurityDepositReportItemDto>> getSecurityDepositReport({
    required int propertyId,
    int? roomId,
    String? bookingCode,
    String? occupantName,
    String? mobile,
    bool? isSDRefund,
    String? checkInFrom,
    String? checkInTo,
    String? checkOutFrom,
    String? checkOutTo,
  });
}

class ReportRemoteDataSource implements IReportRemoteDataSource {
  final Dio dio;

  ReportRemoteDataSource({required this.dio});

  Map<String, dynamic> _buildPayload(Map<String, dynamic> params) {
    return {
      'BusinessUnit': 'DormIn',
      'Parameter': jsonEncode(params),
    };
  }

  @override
  Future<List<PaymentLogDto>> getPaymentLogs({
    required int propertyId,
    int? bookingId,
  }) async {
    final response = await dio.post(
      '/api/Report/GetPaymentLogs',
      data: _buildPayload({
        'propertyId': propertyId,
        'bookingId': bookingId,
      }),
    );

    return SpResultParser.extractMapList(response.data)
        .map(PaymentLogDto.fromJson)
        .toList();
  }

  @override
  Future<List<MiscExpenseDto>> getMiscExpenses({
    required int propertyId,
    int? bookingId,
    String? startDate,
    String? endDate,
  }) async {
    final response = await dio.post(
      '/api/Report/GetMiscExpenses',
      data: _buildPayload({
        'propertyId': propertyId,
        'bookingId': bookingId,
        'startDate': startDate,
        'endDate': endDate,
      }),
    );

    return SpResultParser.extractMapList(response.data)
        .map(MiscExpenseDto.fromJson)
        .toList();
  }

  @override
  Future<RevenueSummaryDto> getRevenue({
    required int propertyId,
    String? startDate,
    String? endDate,
  }) async {
    final response = await dio.post(
      '/api/Report/GetRevenue',
      data: _buildPayload({
        'propertyId': propertyId,
        'startDate': startDate,
        'endDate': endDate,
      }),
    );

    final map = SpResultParser.extractSingleMap(response.data);
    if (map != null) {
      return RevenueSummaryDto.fromJson(map);
    }
    return RevenueSummaryDto();
  }

  @override
  Future<List<OutstandingAdvanceDto>> getOutstandingAdvance({
    required int propertyId,
    int? bookingId,
  }) async {
    final response = await dio.post(
      '/api/Report/GetOutstandingAdvance',
      data: _buildPayload({
        'propertyId': propertyId,
        'bookingId': bookingId,
      }),
    );

    return SpResultParser.extractMapList(response.data)
        .map(OutstandingAdvanceDto.fromJson)
        .toList();
  }

  @override
  Future<List<ActiveBookingDto>> getActiveBookings({
    required int propertyId,
  }) async {
    final response = await dio.post(
      '/api/Report/GetActiveBookings',
      data: _buildPayload({
        'propertyId': propertyId,
      }),
    );

    return SpResultParser.extractMapList(response.data)
        .map(ActiveBookingDto.fromJson)
        .toList();
  }

  @override
  Future<List<DailyCheckinCheckoutDto>> getDailyCheckinCheckout({
    required int propertyId,
    int? roomId,
    String? targetDate,
    String? startDate,
    String? endDate,
    String? bookingStatus,
  }) async {
    final payload = <String, dynamic>{'propertyId': propertyId};
    if (targetDate != null) payload['targetDate'] = targetDate;
    if (roomId != null) payload['roomId'] = roomId;
    if (startDate != null) payload['startDate'] = startDate;
    if (endDate != null) payload['endDate'] = endDate;
    if (bookingStatus != null) payload['bookingStatus'] = bookingStatus;

    final response = await dio.post(
      '/api/Report/GetDailyCheckinCheckout',
      data: _buildPayload(payload),
    );

    return SpResultParser.extractMapList(response.data)
        .map(DailyCheckinCheckoutDto.fromJson)
        .toList();
  }

  @override
  Future<List<OccupantReportItemDto>> getOccupantsReport({
    required int propertyId,
    int? bookingId,
    bool? isCheckedOut,
  }) async {
    final response = await dio.post(
      '/api/Report/GetOccupantsReport',
      data: _buildPayload({
        'propertyId': propertyId,
        'bookingId': bookingId,
        'isCheckedOut': isCheckedOut,
      }),
    );

    return SpResultParser.extractMapList(response.data)
        .map(OccupantReportItemDto.fromJson)
        .toList();
  }

  @override
  Future<List<SecurityDepositReportItemDto>> getSecurityDepositReport({
    required int propertyId,
    int? roomId,
    String? bookingCode,
    String? occupantName,
    String? mobile,
    bool? isSDRefund,
    String? checkInFrom,
    String? checkInTo,
    String? checkOutFrom,
    String? checkOutTo,
  }) async {
    final response = await dio.post(
      '/api/Report/GetSecurityDepositReport',
      data: _buildPayload({
        'propertyId': propertyId,
        'roomId': roomId,
        'bookingCode': bookingCode,
        'occupantName': occupantName,
        'mobile': mobile,
        'isSDRefund': isSDRefund,
        'checkInFrom': checkInFrom,
        'checkInTo': checkInTo,
        'checkOutFrom': checkOutFrom,
        'checkOutTo': checkOutTo,
      }),
    );

    return SpResultParser.extractMapList(response.data)
        .map(SecurityDepositReportItemDto.fromJson)
        .toList();
  }
}
