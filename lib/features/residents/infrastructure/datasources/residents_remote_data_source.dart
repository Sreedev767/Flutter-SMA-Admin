import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';

import '../../../../core/network/sp_result_parser.dart';
import '../../../bookings/domain/services/deposit_settlement_calculator.dart';
import '../../domain/exceptions/residents_exceptions.dart';
import '../dtos/resident_dtos.dart';

abstract class IResidentsRemoteDataSource {
  Future<List<ResidentItemDto>> getOccupants({
    required int propertyId,
    int page = 1,
    int pageSize = 100,
  });

  Future<List<ActiveLeaveDto>> getActiveLeaves({
    required int propertyId,
    int page = 1,
    int pageSize = 100,
  });

  Future<String> insertOccupant(CreateResidentPayload payload);

  Future<String> updateOccupant(UpdateResidentPayload payload);

  Future<String> checkoutOccupant(CheckoutResidentPayload payload);

  Future<String> createLeaveRequest(LeaveRequestPayload payload);

  Future<String> markLeaveReturn({
    required int propertyId,
    required int occupantId,
    int? leaveId,
  });

  Future<String> sendFeeReminder({
    required int propertyId,
    required int occupantId,
    double? dueAmount,
  });

  Future<void> sendWhatsAppToOccupant({
    required String mobile,
    required String message,
  });

  Future<String> markFeeAsPaid(MarkFeePaidPayload payload);

  Future<String> deleteOccupant(int occupantId);
}

/// Live `.NET C#` `OccupantController` & `SMSController` remote data source
/// wired to `Flutter/Dorm-Api/DormApi/Controllers/OccupantController.cs` and
/// `SMSController.cs`.
class ResidentsRemoteDataSource implements IResidentsRemoteDataSource {
  final Dio dio;
  final Random _random = Random();

  ResidentsRemoteDataSource({required this.dio});

  Map<String, dynamic> _buildParameterEntity(Map<String, dynamic> params) {
    return <String, dynamic>{
      'BusinessUnit': 'DormIn',
      'Parameter': jsonEncode(params),
    };
  }

  String _generateIdempotencyKey(String scope) {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final rand = _random.nextInt(999999).toString().padLeft(6, '0');
    return 'dormin-$scope-$ts-$rand';
  }

  Options _idempotentOptions(String scope, {String? contentType}) {
    return Options(
      contentType: contentType,
      headers: <String, dynamic>{
        'Idempotency-Key': _generateIdempotencyKey(scope),
      },
    );
  }

  Never _rethrowTranslated(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    String errorCode = '';
    String message = '';
    String? traceId;

    if (data is Map) {
      errorCode = (data['errorCode'] ?? data['ErrorCode'] ?? '').toString();
      message =
          (data['message'] ??
                  data['Message'] ??
                  data['detail'] ??
                  data['title'] ??
                  '')
              .toString()
              .trim();
      final rawTrace = data['traceId'] ?? data['TraceId'];
      if (rawTrace != null && rawTrace.toString().trim().isNotEmpty) {
        traceId = rawTrace.toString().trim();
      }
    } else if (data is String && data.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map) {
          errorCode =
              (decoded['errorCode'] ?? decoded['ErrorCode'] ?? '').toString();
          message = (decoded['message'] ?? decoded['Message'] ?? '')
              .toString()
              .trim();
        } else {
          message = data.trim();
        }
      } catch (_) {
        message = data.trim();
      }
    }

    if (statusCode == 403) {
      throw ResidentsPermissionDeniedException(
        message.isNotEmpty
            ? message
            : 'You do not have permission to perform this resident action.',
        traceId: traceId,
      );
    }

    if (statusCode == 400 || statusCode == 422) {
      throw ResidentsValidationException(
        message.isNotEmpty
            ? message
            : 'Please verify the entered resident details and try again.',
        statusCode: statusCode,
        errorCode: errorCode.isNotEmpty ? errorCode : 'VALIDATION_ERROR',
        traceId: traceId,
      );
    }

    throw ResidentsException(
      message.isNotEmpty
          ? message
          : (e.message ?? 'Unable to reach server. Please try again.'),
      statusCode: statusCode,
      errorCode: errorCode.isNotEmpty ? errorCode : null,
      traceId: traceId,
    );
  }

  String _assertMutationResult(dynamic raw, {required String fallbackSuccess}) {
    try {
      SpResultParser.assertMutationSuccess(
        raw,
        fallbackMessage: 'Operation could not be saved.',
      );
    } on FormatException catch (e) {
      throw ResidentsValidationException(e.message);
    }
    return SpResultParser.extractMessage(raw) ?? fallbackSuccess;
  }

  @override
  Future<List<ResidentItemDto>> getOccupants({
    required int propertyId,
    int page = 1,
    int pageSize = 100,
  }) async {
    try {
      final response = await dio.post(
        '/api/Occupant/GetOccupants',
        data: _buildParameterEntity(<String, dynamic>{
          'propertyId': propertyId,
          'page': page,
          'pageSize': pageSize,
        }),
      );
      final rows = SpResultParser.extractMapList(response.data);
      return rows
          .map(ResidentItemDto.fromApiMap)
          .where((item) => item.occupantId > 0 || item.fullName.isNotEmpty)
          .toList();
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<List<ActiveLeaveDto>> getActiveLeaves({
    required int propertyId,
    int page = 1,
    int pageSize = 100,
  }) async {
    try {
      final response = await dio.post(
        '/api/Occupant/GetActiveLeaves',
        data: _buildParameterEntity(<String, dynamic>{
          'propertyId': propertyId,
          'page': page,
          'pageSize': pageSize,
        }),
      );
      final rows = SpResultParser.extractMapList(response.data);
      return rows
          .map(ActiveLeaveDto.fromApiMap)
          .where((leave) => leave.occupantId > 0 || leave.leaveId > 0)
          .toList();
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<String> insertOccupant(CreateResidentPayload payload) async {
    final hasBytes =
        payload.kycFileBytesData != null &&
        payload.kycFileBytesData!.isNotEmpty;
    final hasPath =
        payload.kycFilePath != null && payload.kycFilePath!.trim().isNotEmpty;

    if (hasBytes || hasPath) {
      final resolvedName =
          payload.kycFileName ??
          (hasPath ? payload.kycFilePath!.split('/').last : 'kyc_document.jpg');
      final resolvedBytes =
          payload.kycFileBytes ?? payload.kycFileBytesData?.length ?? 0;
      final validation = validateKycDocumentFile(
        fileName: resolvedName,
        byteLength: resolvedBytes,
      );
      if (!validation.isValid) {
        throw ResidentsValidationException(
          validation.errorMessage ?? 'Invalid KYC document file.',
        );
      }
    }

    final normalizedGovtId = payload.govtId != null
        ? AadhaarPrivacyHelper.forTransmission(
            payload.govtId!,
            govtIdType: payload.govtIdType,
          )
        : '';

    final fields = <String, dynamic>{
      'bookingId': payload.bookingId,
      'propertyId': payload.propertyId,
      'roomId': payload.roomId,
      'bedId': payload.bedId,
      if (payload.sessionId != null && payload.sessionId!.isNotEmpty)
        'sessionId': payload.sessionId,
      'occupants[0].name': payload.fullName.trim(),
      'occupants[0].mobile': payload.mobile.trim(),
      if (payload.email != null && payload.email!.trim().isNotEmpty)
        'occupants[0].email': payload.email!.trim(),
      'occupants[0].profession':
          (payload.profession != null && payload.profession!.trim().isNotEmpty)
          ? payload.profession!.trim()
          : 'Resident',
      if (normalizedGovtId.isNotEmpty) 'occupants[0].govtId': normalizedGovtId,
      if (normalizedGovtId.isNotEmpty)
        'occupants[0].govtIdType': payload.govtIdType,
      'occupants[0].checkInDate': payload.checkInDate.toIso8601String(),
      if (payload.checkOutDate != null)
        'occupants[0].checkOutDate': payload.checkOutDate!.toIso8601String(),
    };

    if (hasBytes) {
      fields['occupants[0].file'] = MultipartFile.fromBytes(
        payload.kycFileBytesData!,
        filename: payload.kycFileName ?? 'kyc_document.jpg',
      );
    } else if (hasPath) {
      throw const ResidentsValidationException(
        'KYC document bytes are missing. Please re-attach the file.',
      );
    }

    try {
      final response = await dio.post(
        '/api/Occupant/InsertOccupant',
        data: FormData.fromMap(fields),
        options: _idempotentOptions(
          'insert-occupant',
          contentType: 'multipart/form-data',
        ),
      );
      return _assertMutationResult(
        response.data,
        fallbackSuccess: '${payload.fullName.trim()} admitted successfully.',
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<String> updateOccupant(UpdateResidentPayload payload) async {
    final hasBytes =
        payload.kycFileBytesData != null &&
        payload.kycFileBytesData!.isNotEmpty;
    final hasPath =
        payload.kycFilePath != null && payload.kycFilePath!.trim().isNotEmpty;

    if (hasBytes || hasPath) {
      final resolvedName =
          payload.kycFileName ??
          (hasPath ? payload.kycFilePath!.split('/').last : 'kyc_document.jpg');
      final resolvedBytes =
          payload.kycFileBytes ?? payload.kycFileBytesData?.length ?? 0;
      final validation = validateKycDocumentFile(
        fileName: resolvedName,
        byteLength: resolvedBytes,
      );
      if (!validation.isValid) {
        throw ResidentsValidationException(
          validation.errorMessage ?? 'Invalid KYC document file.',
        );
      }
    }

    final updateGovtId = payload.govtId != null
        ? AadhaarPrivacyHelper.forTransmission(
            payload.govtId!,
            govtIdType: payload.govtIdType,
          )
        : '';

    final fields = <String, dynamic>{
      'occupantId': payload.occupantId,
      'fullName': payload.fullName.trim(),
      'mobile': payload.mobile.trim(),
      if (payload.email != null && payload.email!.trim().isNotEmpty)
        'email': payload.email!.trim(),
      if (updateGovtId.isNotEmpty) 'govtId': updateGovtId,
      if (payload.govtIdType != null && payload.govtIdType!.trim().isNotEmpty)
        'govtIdType': payload.govtIdType!.trim(),
      if (payload.checkInDate != null)
        'checkInDate': payload.checkInDate!.toIso8601String(),
      if (payload.checkOutDate != null)
        'checkOutDate': payload.checkOutDate!.toIso8601String(),
      'isActive': payload.isActive,
    };

    if (hasBytes) {
      fields['file'] = MultipartFile.fromBytes(
        payload.kycFileBytesData!,
        filename: payload.kycFileName ?? 'kyc_document.jpg',
      );
    } else if (hasPath) {
      throw const ResidentsValidationException(
        'KYC document bytes are missing. Please re-attach the file.',
      );
    }

    try {
      final response = await dio.post(
        '/api/Occupant/UpdateOccupant',
        data: FormData.fromMap(fields),
        options: Options(contentType: 'multipart/form-data'),
      );
      return _assertMutationResult(
        response.data,
        fallbackSuccess: 'Resident profile updated.',
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<String> checkoutOccupant(CheckoutResidentPayload payload) async {
    try {
      final response = await dio.post(
        '/api/Occupant/CheckoutOccupant',
        data: _buildParameterEntity(payload.toApiMap()),
        options: _idempotentOptions('checkout-occupant'),
      );
      return _assertMutationResult(
        response.data,
        fallbackSuccess: 'Resident vacated and bed released.',
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<String> createLeaveRequest(LeaveRequestPayload payload) async {
    try {
      final response = await dio.post(
        '/api/Occupant/CreateLeaveRequest',
        data: _buildParameterEntity(payload.toApiMap()),
        options: _idempotentOptions('create-leave'),
      );
      return _assertMutationResult(
        response.data,
        fallbackSuccess: 'Leave request recorded.',
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<String> markLeaveReturn({
    required int propertyId,
    required int occupantId,
    int? leaveId,
  }) async {
    try {
      final response = await dio.post(
        '/api/Occupant/MarkLeaveReturn',
        data: _buildParameterEntity(<String, dynamic>{
          'propertyId': propertyId,
          'occupantId': occupantId,
          if (leaveId != null && leaveId > 0) 'leaveId': leaveId,
          'returnDate': DateTime.now().toIso8601String(),
        }),
        options: _idempotentOptions('mark-leave-return'),
      );
      return _assertMutationResult(
        response.data,
        fallbackSuccess: 'Resident marked as returned.',
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<String> sendFeeReminder({
    required int propertyId,
    required int occupantId,
    double? dueAmount,
  }) async {
    try {
      final response = await dio.post(
        '/api/Occupant/SendFeeReminder',
        data: _buildParameterEntity(<String, dynamic>{
          'propertyId': propertyId,
          'occupantId': occupantId,
          if (dueAmount != null && dueAmount > 0) 'amount': dueAmount,
        }),
      );
      return _assertMutationResult(
        response.data,
        fallbackSuccess: 'Monthly rent reminder sent.',
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<void> sendWhatsAppToOccupant({
    required String mobile,
    required String message,
  }) async {
    try {
      await dio.post(
        '/api/SMS/SendWhatsAppMessageToOccupant',
        data: _buildParameterEntity(<String, dynamic>{
          'to': mobile.trim(),
          'body': message.trim(),
        }),
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<String> markFeeAsPaid(MarkFeePaidPayload payload) async {
    try {
      final response = await dio.post(
        '/api/Occupant/MarkFeeAsPaid',
        data: _buildParameterEntity(payload.toApiMap()),
        options: _idempotentOptions('mark-fee-paid'),
      );
      return _assertMutationResult(
        response.data,
        fallbackSuccess: 'Monthly rent marked as paid.',
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<String> deleteOccupant(int occupantId) async {
    try {
      final response = await dio.delete('/api/Occupant/DeleteOccupant/$occupantId');
      return _assertMutationResult(
        response.data,
        fallbackSuccess: 'Resident record archived.',
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }
}
