import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/network/sp_result_parser.dart';
import '../../domain/exceptions/finance_exceptions.dart';
import '../dtos/finance_dtos.dart';

/// Live HTTP data source wired to `.NET C#` `PaymentController` endpoints.
///
/// Follows the `API_CONTRACT_SUMMARY.md` envelope contract:
/// - Standard SP-backed endpoints accept `ParameterEntity`
///   (`{"BusinessUnit": "DormIn", "Parameter": jsonEncode({...})}`).
/// - `POST /api/Payment/ReversePayment` accepts a direct JSON `ReversePaymentRequest`.
/// - `DeletePayment` is NEVER invoked (immutable financial ledger).
class FinanceRemoteDataSource {
  final Dio _dio;
  static const String _businessUnit = 'DormIn';

  const FinanceRemoteDataSource(this._dio);

  Map<String, dynamic> _envelope(Map<String, dynamic> parameter) => {
    'BusinessUnit': _businessUnit,
    'Parameter': jsonEncode(parameter),
  };

  Future<dynamic> _postParameterEndpoint(
    String path,
    Map<String, dynamic> parameter, {
    String? idempotencyKey,
  }) async {
    try {
      final options = (idempotencyKey != null && idempotencyKey.isNotEmpty)
          ? Options(headers: {'Idempotency-Key': idempotencyKey})
          : null;
      final response = await _dio.post<dynamic>(
        path,
        data: _envelope(parameter),
        options: options,
      );
      return response.data;
    } on DioException catch (e) {
      _rethrowMappedException(e);
    }
  }

  Never _rethrowMappedException(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    String errorCode = '';
    String message = e.message ?? 'Request failed.';
    String? requiredFeature;

    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      errorCode = (map['errorCode'] ?? map['ErrorCode'] ?? '').toString();
      final bodyMsg = (map['message'] ?? map['Message'] ?? '').toString();
      if (bodyMsg.isNotEmpty) message = bodyMsg;
      final feature = map['requiredFeature'] ?? map['RequiredFeature'];
      if (feature != null && feature.toString().isNotEmpty) {
        requiredFeature = feature.toString();
      }
    }

    if (statusCode == 403) {
      final resolvedCode = errorCode.isNotEmpty
          ? errorCode
          : 'PERMISSION_DENIED';
      throw FinanceFeatureLockedException(
        errorCode: resolvedCode,
        message: message,
        requiredFeature: requiredFeature,
      );
    }

    if (statusCode == 409) {
      final resolvedCode = errorCode.isNotEmpty
          ? errorCode
          : 'PAYMENT_IMMUTABLE';
      throw PaymentImmutableException(
        errorCode: resolvedCode,
        message: message,
      );
    }

    throw e;
  }

  /// `POST /api/Payment/AddPayment` (Idempotency-Key protected)
  Future<int> addPayment(
    Map<String, dynamic> parameter, {
    String? idempotencyKey,
  }) async {
    final raw = await _postParameterEndpoint(
      '/api/Payment/AddPayment',
      parameter,
      idempotencyKey: idempotencyKey,
    );
    SpResultParser.assertMutationSuccess(
      raw,
      fallbackMessage: 'Unable to record payment.',
    );
    final rows = SpResultParser.extractMapList(raw);
    if (rows.isNotEmpty) {
      final first = rows.first;
      for (final key in [
        'PaymentId',
        'paymentId',
        'PaymentID',
        'NewPaymentId',
        'Id',
        'id',
      ]) {
        final v = first[key];
        if (v is int && v > 0) return v;
        if (v is num && v > 0) return v.toInt();
        if (v is String) {
          final parsed = int.tryParse(v.trim());
          if (parsed != null && parsed > 0) return parsed;
        }
      }
    }
    return 0;
  }

  /// `POST /api/Payment/ListPayment`
  Future<List<Map<String, dynamic>>> listPayments({
    required int propertyId,
    int pageNumber = 1,
    int pageSize = 50,
    String? paymentType,
    String? category,
    String? search,
  }) async {
    final raw = await _postParameterEndpoint('/api/Payment/ListPayment', {
      'propertyId': propertyId,
      'pageNumber': pageNumber,
      'pageSize': pageSize.clamp(1, 100),
      if (paymentType != null && paymentType.isNotEmpty) 'type': paymentType,
      if (category != null && category.isNotEmpty) 'category': category,
      if (search != null && search.trim().isNotEmpty)
        'searchText': search.trim(),
    });
    return SpResultParser.extractMapList(raw);
  }

  /// `POST /api/Payment/ListPaymentSummary` (Sensitive: `FINANCE_FULL_PNL`)
  Future<Map<String, dynamic>> listPaymentSummary({
    required int propertyId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final raw = await _postParameterEndpoint(
      '/api/Payment/ListPaymentSummary',
      {
        'propertyId': propertyId,
        if (fromDate != null) 'startDate': _toDateOnly(fromDate),
        if (toDate != null) 'endDate': _toDateOnly(toDate),
      },
    );
    final rows = SpResultParser.extractMapList(raw);
    if (rows.isNotEmpty) return rows.first;
    final extracted = SpResultParser.extractData(raw);
    if (extracted is Map) return Map<String, dynamic>.from(extracted);
    return const {};
  }

  /// `POST /api/Payment/GetPaymentDetails`
  Future<Map<String, dynamic>?> getPaymentDetails({
    required int propertyId,
    required int paymentId,
  }) async {
    final raw = await _postParameterEndpoint(
      '/api/Payment/GetPaymentDetails',
      {'propertyId': propertyId, 'paymentId': paymentId},
    );
    final rows = SpResultParser.extractMapList(raw);
    if (rows.isNotEmpty) return rows.first;
    return null;
  }

  /// `POST /api/Payment/ListPaymentCategorySummary` (Sensitive: `FINANCE_FULL_PNL`)
  Future<List<Map<String, dynamic>>> listPaymentCategorySummary({
    required int propertyId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final raw = await _postParameterEndpoint(
      '/api/Payment/ListPaymentCategorySummary',
      {
        'propertyId': propertyId,
        if (fromDate != null) 'startDate': _toDateOnly(fromDate),
        if (toDate != null) 'endDate': _toDateOnly(toDate),
      },
    );
    return SpResultParser.extractMapList(raw);
  }

  /// `POST /api/Payment/ListMonthlyProfitLoss` (Sensitive: `FINANCE_FULL_PNL`)
  Future<List<Map<String, dynamic>>> listMonthlyProfitLoss({
    required int propertyId,
    int months = 6,
  }) async {
    final raw = await _postParameterEndpoint(
      '/api/Payment/ListMonthlyProfitLoss',
      {'propertyId': propertyId, 'months': months},
    );
    return SpResultParser.extractMapList(raw);
  }

  /// `POST /api/Payment/GetPaymentLogs` (Sensitive: `AUDIT_LOGS_VIEW`)
  Future<List<Map<String, dynamic>>> getPaymentLogs({
    required int propertyId,
    int pageNumber = 1,
    int pageSize = 50,
  }) async {
    final raw = await _postParameterEndpoint('/api/Payment/GetPaymentLogs', {
      'propertyId': propertyId,
      'pageNumber': pageNumber,
      'pageSize': pageSize.clamp(1, 100),
    });
    return SpResultParser.extractMapList(raw);
  }

  /// `POST /api/Payment/ListPendingPayments`
  Future<List<Map<String, dynamic>>> listPendingPayments({
    required int propertyId,
  }) async {
    final raw = await _postParameterEndpoint(
      '/api/Payment/ListPendingPayments',
      {'propertyId': propertyId},
    );
    return SpResultParser.extractMapList(raw);
  }

  /// `POST /api/Payment/GetFeeHistory`
  Future<List<Map<String, dynamic>>> getFeeHistory({
    required int propertyId,
    int? bookingId,
  }) async {
    final raw = await _postParameterEndpoint('/api/Payment/GetFeeHistory', {
      'propertyId': propertyId,
      if (bookingId != null && bookingId > 0) 'bookingId': bookingId,
    });
    return SpResultParser.extractMapList(raw);
  }

  static String _toDateOnly(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  /// `POST /api/Payment/ReversePayment` (Immutable Credit-Note reversal)
  Future<ReversePaymentResultDto> reversePayment(
    ReversePaymentPayload payload, {
    String? idempotencyKey,
  }) async {
    try {
      final options = (idempotencyKey != null && idempotencyKey.isNotEmpty)
          ? Options(headers: {'Idempotency-Key': idempotencyKey})
          : null;
      final response = await _dio.post<dynamic>(
        '/api/Payment/ReversePayment',
        data: payload.toJson(),
        options: options,
      );
      final data = response.data;
      SpResultParser.assertMutationSuccess(
        data,
        fallbackMessage: 'Unable to reverse payment.',
      );
      if (data is Map) {
        final dto = ReversePaymentResultDto.fromApiMap(
          Map<String, dynamic>.from(data),
        );
        if (!dto.success) {
          throw const FormatException(
            'Payment reversal was rejected by the server.',
          );
        }
        return dto;
      }
      final rows = SpResultParser.extractMapList(data);
      if (rows.isNotEmpty) {
        final dto = ReversePaymentResultDto.fromApiMap(rows.first);
        if (!dto.success) {
          throw const FormatException(
            'Payment reversal was rejected by the server.',
          );
        }
        return dto;
      }
      final msg = SpResultParser.extractMessage(data);
      if (msg != null && msg.isNotEmpty) {
        return ReversePaymentResultDto(
          success: true,
          originalPaymentId: payload.paymentId,
          propertyId: payload.propertyId,
          reason: payload.reason,
          referenceNo: payload.referenceNo ?? '',
        );
      }
      throw const FormatException(
        'Unexpected empty response from ReversePayment.',
      );
    } on DioException catch (e) {
      _rethrowMappedException(e);
    }
  }
}
