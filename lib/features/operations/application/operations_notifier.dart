import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/permissions/permissions_provider.dart';
import '../../authentication/application/auth_notifier.dart';
import '../domain/operations_models.dart';
import '../infrastructure/operations_repository.dart';

final operationsRepositoryProvider = Provider<OperationsRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return OperationsRepository(dio: dio);
});

class OperationsState {
  final bool isLoading;
  final String? error;
  final MasterPortfolioSummary portfolio;
  final List<HousekeepingRoomItem> housekeepingRooms;
  final List<MaintenanceTicketItem> maintenanceTickets;
  final KitchenForecastSummary kitchenForecast;
  final PropertyTaxSettings taxSettings;
  final AnnualTaxSummary annualTax;
  final List<PriorityAlertItem> alerts;
  final List<RoomServiceItem> roomServiceRequests;
  final List<DynamicPricingRuleItem> pricingRules;
  final HostLinkedAccountModel linkedAccount;
  final List<SplitSettlementItem> settlements;
  final PremiumIntelligenceOverview premiumAi;

  const OperationsState({
    this.isLoading = false,
    this.error,
    this.portfolio = const MasterPortfolioSummary(),
    this.housekeepingRooms = const [],
    this.maintenanceTickets = const [],
    this.kitchenForecast = const KitchenForecastSummary(),
    this.taxSettings = const PropertyTaxSettings(propertyId: 0),
    this.annualTax = const AnnualTaxSummary(fiscalYear: 2026),
    this.alerts = const [],
    this.roomServiceRequests = const [],
    this.pricingRules = const [],
    this.linkedAccount = const HostLinkedAccountModel(propertyId: 0),
    this.settlements = const [],
    this.premiumAi = const PremiumIntelligenceOverview(),
  });

  int get unreadAlertsCount => alerts.where((a) => !a.isRead).length;
  int get criticalUnreadCount => alerts.where((a) => !a.isRead && a.isCritical).length;

  OperationsState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    MasterPortfolioSummary? portfolio,
    List<HousekeepingRoomItem>? housekeepingRooms,
    List<MaintenanceTicketItem>? maintenanceTickets,
    KitchenForecastSummary? kitchenForecast,
    PropertyTaxSettings? taxSettings,
    AnnualTaxSummary? annualTax,
    List<PriorityAlertItem>? alerts,
    List<RoomServiceItem>? roomServiceRequests,
    List<DynamicPricingRuleItem>? pricingRules,
    HostLinkedAccountModel? linkedAccount,
    List<SplitSettlementItem>? settlements,
    PremiumIntelligenceOverview? premiumAi,
  }) {
    return OperationsState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      portfolio: portfolio ?? this.portfolio,
      housekeepingRooms: housekeepingRooms ?? this.housekeepingRooms,
      maintenanceTickets: maintenanceTickets ?? this.maintenanceTickets,
      kitchenForecast: kitchenForecast ?? this.kitchenForecast,
      taxSettings: taxSettings ?? this.taxSettings,
      annualTax: annualTax ?? this.annualTax,
      alerts: alerts ?? this.alerts,
      roomServiceRequests: roomServiceRequests ?? this.roomServiceRequests,
      pricingRules: pricingRules ?? this.pricingRules,
      linkedAccount: linkedAccount ?? this.linkedAccount,
      settlements: settlements ?? this.settlements,
      premiumAi: premiumAi ?? this.premiumAi,
    );
  }
}

class OperationsNotifier extends StateNotifier<OperationsState> {
  final OperationsRepository repository;

  OperationsNotifier({required this.repository}) : super(const OperationsState());

  Future<void> loadForProperty(int propertyId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final year = DateTime.now().year;
      final results = await Future.wait([
        repository.fetchHousekeeping(propertyId),
        repository.fetchMaintenanceTickets(propertyId),
        repository.fetchKitchenForecast(propertyId),
        repository.fetchTaxConfig(propertyId),
        repository.fetchAnnualTaxReport(propertyId, year),
        repository.fetchNotificationFeed(propertyId: propertyId),
        repository.fetchRoomService(propertyId),
        repository.fetchPricingRules(propertyId),
      ]);

      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        housekeepingRooms: results[0] as List<HousekeepingRoomItem>,
        maintenanceTickets: results[1] as List<MaintenanceTicketItem>,
        kitchenForecast: results[2] as KitchenForecastSummary,
        taxSettings: results[3] as PropertyTaxSettings,
        annualTax: results[4] as AnnualTaxSummary,
        alerts: results[5] as List<PriorityAlertItem>,
        roomServiceRequests: results[6] as List<RoomServiceItem>,
        pricingRules: results[7] as List<DynamicPricingRuleItem>,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMasterPortfolio() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final summary = await repository.fetchMasterPortfolio();
      if (!mounted) return;
      state = state.copyWith(isLoading: false, portfolio: summary);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadOwnerPayouts(int propertyId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final results = await Future.wait([
        repository.fetchLinkedAccount(propertyId),
        repository.fetchSplitSettlements(propertyId),
      ]);
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        linkedAccount: results[0] as HostLinkedAccountModel,
        settlements: results[1] as List<SplitSettlementItem>,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> saveLinkedAccount({
    required int propertyId,
    required String linkedAccountId,
    required double commissionPercent,
  }) async {
    final saved = await repository.saveLinkedAccount(
      propertyId: propertyId,
      linkedAccountId: linkedAccountId,
      commissionPercent: commissionPercent,
    );
    if (!mounted) return;
    state = state.copyWith(linkedAccount: saved);
  }

  Future<bool> refundSplitOrder({
    required int propertyId,
    required int paymentOrderId,
    required String reason,
  }) async {
    final ok = await repository.refundSplitOrder(
      propertyId: propertyId,
      paymentOrderId: paymentOrderId,
      reason: reason,
    );
    if (ok && mounted) {
      await loadOwnerPayouts(propertyId);
    }
    return ok;
  }

  Future<void> loadPremiumIntelligence(
    int propertyId, {
    int requestedStayDays = 30,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final ai = await repository.fetchPremiumIntelligence(
        propertyId: propertyId,
        requestedStayDays: requestedStayDays,
      );
      if (!mounted) return;
      state = state.copyWith(isLoading: false, premiumAi: ai);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateRoomServiceStatus({
    required int propertyId,
    required int requestId,
    required String status,
  }) async {
    await repository.updateRoomServiceStatus(
      propertyId: propertyId,
      requestId: requestId,
      status: status,
    );
    if (!mounted) return;
    final refreshed = await repository.fetchRoomService(propertyId);
    if (!mounted) return;
    state = state.copyWith(roomServiceRequests: refreshed);
  }

  Future<bool> createPricingRule({
    required int propertyId,
    required String ruleName,
    required String triggerType,
    int? minOccupancyPercent,
    int? minStayNights,
    required double adjustmentValue,
  }) async {
    final ok = await repository.createPricingRule(
      propertyId: propertyId,
      ruleName: ruleName,
      triggerType: triggerType,
      minOccupancyPercent: minOccupancyPercent,
      minStayNights: minStayNights,
      adjustmentValue: adjustmentValue,
    );
    if (ok && mounted) {
      final rules = await repository.fetchPricingRules(propertyId);
      if (!mounted) return ok;
      state = state.copyWith(pricingRules: rules);
    }
    return ok;
  }

  Future<void> quickCheckOffMeal({
    required int propertyId,
    required int occupantId,
    required String mealSlot,
  }) async {
    await repository.markMealCheckOff(
      propertyId: propertyId,
      occupantId: occupantId,
      mealSlot: mealSlot,
    );
    if (!mounted) return;
    final forecast = await repository.fetchKitchenForecast(propertyId);
    if (!mounted) return;
    state = state.copyWith(kitchenForecast: forecast);
  }

  Future<void> updateRoomHousekeeping({
    required int propertyId,
    required int roomId,
    required HousekeepingStatus status,
  }) async {
    final previous = state.housekeepingRooms;
    state = state.copyWith(
      housekeepingRooms: previous
          .map((r) => r.roomId == roomId ? r.copyWith(status: status) : r)
          .toList(),
    );
    try {
      await repository.updateHousekeepingStatus(
        propertyId: propertyId,
        roomId: roomId,
        status: status,
      );
    } catch (_) {
      if (!mounted) return;
      state = state.copyWith(housekeepingRooms: previous);
    }
  }

  Future<bool> createMaintenanceTicket({
    required int propertyId,
    required String title,
    required String description,
    required String priority,
  }) async {
    final ok = await repository.createMaintenanceTicket(
      propertyId: propertyId,
      title: title,
      description: description,
      priority: priority,
    );
    if (ok && mounted) {
      final list = await repository.fetchMaintenanceTickets(propertyId);
      if (!mounted) return ok;
      state = state.copyWith(maintenanceTickets: list);
    }
    return ok;
  }

  Future<void> resolveMaintenanceTicket({
    required int propertyId,
    required int ticketId,
  }) async {
    await repository.updateMaintenanceStatus(
      propertyId: propertyId,
      ticketId: ticketId,
      status: 'Resolved',
    );
    if (!mounted) return;
    final list = await repository.fetchMaintenanceTickets(propertyId);
    if (!mounted) return;
    state = state.copyWith(maintenanceTickets: list);
  }

  Future<bool> saveTaxSettings(PropertyTaxSettings next) async {
    final ok = await repository.saveTaxConfig(next);
    if (ok && mounted) {
      final annual = await repository.fetchAnnualTaxReport(
        next.propertyId,
        DateTime.now().year,
      );
      if (!mounted) return ok;
      state = state.copyWith(taxSettings: next, annualTax: annual);
    }
    return ok;
  }

  Future<void> markAlertRead(int notificationId) async {
    state = state.copyWith(
      alerts: state.alerts
          .map((a) => a.notificationId == notificationId ? a.copyWith(isRead: true) : a)
          .toList(),
    );
    try {
      await repository.markAlertRead(notificationId);
    } catch (_) {}
  }

  Future<void> markAllAlertsRead(int propertyId) async {
    state = state.copyWith(
      alerts: state.alerts.map((a) => a.copyWith(isRead: true)).toList(),
    );
    try {
      await repository.markAllAlertsRead(propertyId);
    } catch (_) {}
  }

  Future<void> sendBroadcast({
    required int propertyId,
    required int tier,
    required String title,
    required String body,
  }) async {
    await repository.sendBroadcast(
      propertyId: propertyId,
      tier: tier,
      title: title,
      body: body,
    );
    if (!mounted) return;
    final feed = await repository.fetchNotificationFeed(propertyId: propertyId);
    if (!mounted) return;
    state = state.copyWith(alerts: feed);
  }
}

final operationsNotifierProvider =
    StateNotifierProvider<OperationsNotifier, OperationsState>((ref) {
      final repo = ref.watch(operationsRepositoryProvider);
      final notifier = OperationsNotifier(repository: repo);
      final activePropertyId = ref.watch(activePropertyIdProvider);
      if (activePropertyId != null && activePropertyId > 0) {
        Future.microtask(() => notifier.loadForProperty(activePropertyId));
      }
      return notifier;
    });
