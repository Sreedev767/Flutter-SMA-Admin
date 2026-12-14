import 'package:dio/dio.dart';

import '../../../core/network/sp_result_parser.dart';
import '../domain/operations_models.dart';

class OperationsRepository {
  final Dio dio;

  OperationsRepository({required this.dio});

  Future<MasterPortfolioSummary> fetchMasterPortfolio() async {
    try {
      final res = await dio.get('/api/Operations/MasterDashboard');
      final data = _unwrapMap(res.data);
      return MasterPortfolioSummary.fromJson(data);
    } catch (_) {
      return const MasterPortfolioSummary();
    }
  }

  Future<List<HousekeepingRoomItem>> fetchHousekeeping(int propertyId) async {
    try {
      final res = await dio.get(
        '/api/Operations/Housekeeping',
        queryParameters: {'propertyId': propertyId},
      );
      return _unwrapList(res.data).map(HousekeepingRoomItem.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> updateHousekeepingStatus({
    required int propertyId,
    required int roomId,
    required HousekeepingStatus status,
    String? notes,
  }) async {
    final res = await dio.put(
      '/api/Operations/Housekeeping/$roomId',
      data: {
        'propertyId': propertyId,
        'status': status.apiValue,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
    return res.statusCode != null &&
        res.statusCode! >= 200 &&
        res.statusCode! < 300;
  }

  Future<List<MaintenanceTicketItem>> fetchMaintenanceTickets(
    int propertyId,
  ) async {
    try {
      final res = await dio.get(
        '/api/Maintenance/List',
        queryParameters: {'propertyId': propertyId, 'page': 1, 'pageSize': 50},
      );
      final raw = res.data;
      if (raw is Map<String, dynamic> && raw['items'] is List) {
        return (raw['items'] as List)
            .whereType<Map<String, dynamic>>()
            .map(MaintenanceTicketItem.fromJson)
            .toList();
      }
      return _unwrapList(raw).map(MaintenanceTicketItem.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> createMaintenanceTicket({
    required int propertyId,
    required String title,
    required String description,
    required String priority,
    int? roomId,
  }) async {
    final res = await dio.post(
      '/api/Maintenance/Create',
      data: {
        'propertyId': propertyId,
        'title': title,
        'description': description,
        'priority': priority,
        'roomId': ?roomId,
      },
    );
    return res.statusCode != null &&
        res.statusCode! >= 200 &&
        res.statusCode! < 300;
  }

  Future<bool> updateMaintenanceStatus({
    required int propertyId,
    required int ticketId,
    required String status,
  }) async {
    final res = await dio.put(
      '/api/Maintenance/UpdateStatus',
      data: {'propertyId': propertyId, 'requestId': ticketId, 'status': status},
    );
    return res.statusCode != null &&
        res.statusCode! >= 200 &&
        res.statusCode! < 300;
  }

  Future<KitchenForecastSummary> fetchKitchenForecast(int propertyId) async {
    try {
      final res = await dio.get(
        '/api/Operations/KitchenReport',
        queryParameters: {'propertyId': propertyId},
      );
      return KitchenForecastSummary.fromJson(_unwrapMap(res.data));
    } catch (_) {
      return const KitchenForecastSummary();
    }
  }

  Future<PropertyTaxSettings> fetchTaxConfig(int propertyId) async {
    try {
      final res = await dio.get(
        '/api/Operations/TaxConfig',
        queryParameters: {'propertyId': propertyId},
      );
      return PropertyTaxSettings.fromJson(_unwrapMap(res.data), propertyId);
    } catch (_) {
      return PropertyTaxSettings(propertyId: propertyId);
    }
  }

  Future<bool> saveTaxConfig(PropertyTaxSettings settings) async {
    final res = await dio.put(
      '/api/Operations/TaxConfig',
      data: settings.toJson(),
    );
    return res.statusCode != null &&
        res.statusCode! >= 200 &&
        res.statusCode! < 300;
  }

  Future<AnnualTaxSummary> fetchAnnualTaxReport(
    int propertyId,
    int fiscalYear,
  ) async {
    try {
      final res = await dio.get(
        '/api/Operations/AnnualTaxReport',
        queryParameters: {'propertyId': propertyId, 'fiscalYear': fiscalYear},
      );
      return AnnualTaxSummary.fromJson(_unwrapMap(res.data));
    } catch (_) {
      return AnnualTaxSummary(fiscalYear: fiscalYear);
    }
  }

  Future<List<PriorityAlertItem>> fetchNotificationFeed({
    int? propertyId,
    int? tier,
  }) async {
    try {
      final res = await dio.get(
        '/api/PriorityNotifications/Feed',
        queryParameters: {
          if (propertyId != null && propertyId > 0) 'propertyId': propertyId,
          'tier': ?tier,
          'limit': 50,
        },
      );
      return _unwrapList(res.data).map(PriorityAlertItem.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> markAlertRead(int notificationId) async {
    await dio.post('/api/PriorityNotifications/$notificationId/Read');
  }

  Future<void> markAllAlertsRead(int? propertyId) async {
    await dio.post(
      '/api/PriorityNotifications/ReadAll',
      queryParameters: {
        if (propertyId != null && propertyId > 0) 'propertyId': propertyId,
      },
    );
  }

  Future<void> sendBroadcast({
    required int propertyId,
    required int tier,
    required String title,
    required String body,
    String? routeTarget,
  }) async {
    await dio.post(
      '/api/PriorityNotifications/Broadcast',
      data: {
        'propertyId': propertyId,
        'tier': tier,
        'eventType': tier == 1 ? 'EMERGENCY_BROADCAST' : 'OWNER_NOTICE',
        'title': title,
        'body': body,
        'routeTarget': routeTarget ?? '/notifications',
      },
    );
  }

  // ======================== STEP 7: ROOM SERVICE, PRICING, MEAL CHECK-OFF, DIGILOCKER ========================
  Future<List<RoomServiceItem>> fetchRoomService(int propertyId) async {
    try {
      final res = await dio.get(
        '/api/v1/Operations/RoomService',
        queryParameters: {'propertyId': propertyId},
      );
      return _unwrapList(res.data).map(RoomServiceItem.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> updateRoomServiceStatus({
    required int propertyId,
    required int requestId,
    required String status,
  }) async {
    final res = await dio.patch(
      '/api/v1/Operations/RoomService/$requestId',
      data: {'propertyId': propertyId, 'status': status},
    );
    return res.statusCode != null &&
        res.statusCode! >= 200 &&
        res.statusCode! < 300;
  }

  Future<List<DynamicPricingRuleItem>> fetchPricingRules(int propertyId) async {
    try {
      final res = await dio.get(
        '/api/v1/Operations/PricingRules',
        queryParameters: {'propertyId': propertyId},
      );
      return _unwrapList(
        res.data,
      ).map(DynamicPricingRuleItem.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> createPricingRule({
    required int propertyId,
    required String ruleName,
    required String triggerType,
    int? minOccupancyPercent,
    int? minStayNights,
    required double adjustmentValue,
  }) async {
    final res = await dio.post(
      '/api/v1/Operations/PricingRules',
      data: {
        'propertyId': propertyId,
        'ruleName': ruleName,
        'triggerType': triggerType,
        'minOccupancyPercent': ?minOccupancyPercent,
        'minStayNights': ?minStayNights,
        'adjustmentType': 'PERCENT',
        'adjustmentValue': adjustmentValue,
        'isActive': true,
      },
    );
    return res.statusCode != null &&
        res.statusCode! >= 200 &&
        res.statusCode! < 300;
  }

  Future<bool> markMealCheckOff({
    required int propertyId,
    required int occupantId,
    required String mealSlot,
    bool isCheckedOff = true,
  }) async {
    final res = await dio.post(
      '/api/v1/Operations/MealCheckOff',
      data: {
        'propertyId': propertyId,
        'occupantId': occupantId,
        'serviceDate': DateTime.now().toIso8601String(),
        'mealSlot': mealSlot,
        'isCheckedOff': isCheckedOff,
      },
    );
    return res.statusCode != null &&
        res.statusCode! >= 200 &&
        res.statusCode! < 300;
  }

  Future<DigiLockerStatusModel> fetchDigiLockerStatus({
    required int propertyId,
    required int userId,
  }) async {
    try {
      final res = await dio.get(
        '/api/v1/DigiLocker/Status/$userId',
        queryParameters: {'propertyId': propertyId},
      );
      return DigiLockerStatusModel.fromJson(_unwrapMap(res.data));
    } catch (_) {
      return DigiLockerStatusModel(propertyId: propertyId, userId: userId);
    }
  }

  Future<DigiLockerStatusModel> completeDigiLockerVerification({
    required int propertyId,
    required int userId,
    required String verifiedFullName,
  }) async {
    final token =
        'DL-SETU-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final res = await dio.post(
      '/api/v1/DigiLocker/Callback',
      data: {
        'propertyId': propertyId,
        'userId': userId,
        'verifiedFullName': verifiedFullName,
        'issuerReferenceToken': token,
        'verified': true,
      },
    );
    SpResultParser.assertMutationSuccess(
      res.data,
      fallbackMessage: 'DigiLocker verification failed on server.',
    );
    final status = DigiLockerStatusModel.fromJson(_unwrapMap(res.data));
    if (!status.isVerified) {
      throw const FormatException(
        'DigiLocker verification was not confirmed by the server.',
      );
    }
    return status;
  }

  // ======================== STEP 8: OWNER SPLIT PAYOUTS & REFUNDS ========================
  Future<HostLinkedAccountModel> fetchLinkedAccount(int propertyId) async {
    try {
      final res = await dio.get(
        '/api/v1/SplitPayments/LinkedAccount',
        queryParameters: {'propertyId': propertyId},
      );
      return HostLinkedAccountModel.fromJson(_unwrapMap(res.data), propertyId);
    } catch (_) {
      return HostLinkedAccountModel(propertyId: propertyId);
    }
  }

  Future<HostLinkedAccountModel> saveLinkedAccount({
    required int propertyId,
    required String linkedAccountId,
    required double commissionPercent,
  }) async {
    final res = await dio.post(
      '/api/v1/SplitPayments/LinkedAccount',
      data: {
        'propertyId': propertyId,
        'linkedAccountId': linkedAccountId,
        'onboardingStatus': 'ACTIVE',
        'commissionPercent': commissionPercent,
      },
    );
    return HostLinkedAccountModel.fromJson(_unwrapMap(res.data), propertyId);
  }

  Future<List<SplitSettlementItem>> fetchSplitSettlements(
    int propertyId,
  ) async {
    try {
      final res = await dio.get(
        '/api/v1/SplitPayments/Settlements',
        queryParameters: {'propertyId': propertyId},
      );
      return _unwrapList(res.data).map(SplitSettlementItem.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> refundSplitOrder({
    required int propertyId,
    required int paymentOrderId,
    required String reason,
  }) async {
    final res = await dio.post(
      '/api/v1/SplitPayments/Refund',
      data: {
        'propertyId': propertyId,
        'paymentOrderId': paymentOrderId,
        'reason': reason,
        'idempotencyKey':
            'refund_${paymentOrderId}_${DateTime.now().millisecondsSinceEpoch}',
      },
    );
    return res.statusCode != null &&
        res.statusCode! >= 200 &&
        res.statusCode! < 300;
  }

  // ======================== STEP 9: PREMIUM AI INTELLIGENCE ========================
  Future<PremiumIntelligenceOverview> fetchPremiumIntelligence({
    required int propertyId,
    int requestedStayDays = 30,
  }) async {
    try {
      final res = await dio.get(
        '/api/v1/PremiumIntelligence/Overview',
        queryParameters: {
          'propertyId': propertyId,
          'requestedStayDays': requestedStayDays,
        },
      );
      return PremiumIntelligenceOverview.fromJson(_unwrapMap(res.data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 403) {
        return const PremiumIntelligenceOverview(
          isUpgradeRequired: true,
          subscriptionTier: 'BASIC',
        );
      }
      return const PremiumIntelligenceOverview();
    } catch (_) {
      return const PremiumIntelligenceOverview();
    }
  }

  Map<String, dynamic> _unwrapMap(dynamic raw) {
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      final data = map['data'];
      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
      return map;
    }
    return const {};
  }

  List<Map<String, dynamic>> _unwrapList(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      final candidate = map['data'] ?? map['items'];
      if (candidate is List) {
        return candidate
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    }
    return const [];
  }
}
