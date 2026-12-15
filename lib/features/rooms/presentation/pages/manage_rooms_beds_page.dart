import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/router/safe_navigation.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../../core/security/subscription/property_subscription_model.dart';
import '../../../../core/security/subscription/property_subscription_provider.dart';
import '../../../../core/security/subscription/subscription_quota_card.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../dashboard/domain/entities/plan_entitlement_model.dart';
import '../../../dashboard/presentation/widgets/priority/property_setup_sheet.dart';
import '../../application/rooms_notifier.dart';
import '../../application/rooms_state.dart';
import '../../infrastructure/dtos/room_bed_dtos.dart';
import '../widgets/bed_action_sheets.dart';
import '../widgets/bed_status_style.dart';
import '../widgets/room_board_controls.dart';
import '../widgets/room_floor_card.dart';
import '../widgets/rooms_skeleton_loader.dart';

/// Dedicated Room & Bed Setup Management screen (`/properties/:propertyId/rooms`).
///
/// Houses all inventory setup & plan-capacity controls separated from the daily
/// Bookings Board (`Decision #3`):
/// - Live `SubscriptionQuotaBanner` + Plan Comparison upgrade sheet
/// - `+ Add Room` / `+ Add Unit` (quota-gated) and `+ Bed` editors
/// - `Floors & Setup` hub (with Phase 0.5 floor lock when rooms exist) + Room Types
/// - Full Edit/Archive Room (`/rooms/:roomId`) and Edit/Archive Bed actions
class ManageRoomsBedsPage extends ConsumerStatefulWidget {
  final int propertyId;

  const ManageRoomsBedsPage({super.key, required this.propertyId});

  @override
  ConsumerState<ManageRoomsBedsPage> createState() =>
      _ManageRoomsBedsPageState();
}

class _ManageRoomsBedsPageState extends ConsumerState<ManageRoomsBedsPage> {
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();

  void _syncProperty(int targetId) {
    if (targetId <= 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final active = ref.read(activePropertyIdProvider);
      if (active != targetId) {
        ref.read(activePropertyIdProvider.notifier).selectProperty(targetId);
        return;
      }
      final roomsState = ref.read(roomsNotifierProvider);
      if (roomsState.propertyId != targetId ||
          (!roomsState.hasLoaded && !roomsState.isLoading) ||
          roomsState.errorMessage != null) {
        ref
            .read(roomsNotifierProvider.notifier)
            .loadBoard(propertyId: targetId);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _syncProperty(widget.propertyId);
  }

  @override
  void didUpdateWidget(covariant ManageRoomsBedsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.propertyId != widget.propertyId) {
      _syncProperty(widget.propertyId);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _effectivePropertyId {
    if (widget.propertyId > 0) return widget.propertyId;
    return ref.read(activePropertyIdProvider) ?? 0;
  }

  Future<void> _refresh() async {
    HapticFeedback.lightImpact();
    final propertyId = _effectivePropertyId;
    if (propertyId > 0) {
      ref.invalidate(propertySubscriptionProvider);
      await ref
          .read(roomsNotifierProvider.notifier)
          .loadBoard(propertyId: propertyId, isRefresh: true);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.appleRed : AppColors.appleGreen,
      ),
    );
  }

  Future<void> _openPlanComparison(
    PropertySubscriptionSnapshot snapshot,
    RoomsState roomsState, {
    String? blockedReason,
  }) async {
    await showSubscriptionPlanComparisonSheet(
      context: context,
      snapshot: snapshot,
      liveRoomCount: roomsState.rooms.length,
      liveBedCount: roomsState.totalBedsCount,
      limitBlockedReason: blockedReason,
    );
  }

  Future<void> _openFloorsAndTypesSetup(
    int propertyId,
    RoomsState roomsState,
  ) async {
    final freshLookups = propertyId > 0
        ? await ref
              .read(roomsNotifierProvider.notifier)
              .ensureLookupsLoaded(propertyId: propertyId)
        : roomsState.lookups;
    if (!mounted) return;
    final latestState = ref.read(roomsNotifierProvider);
    final activeProperty = ref.read(activePropertyProvider);
    final subType = ref.read(activePropertySubTypeProvider);
    final authUserId = ref.read(authNotifierProvider).user.userId;
    final userId = authUserId > 0
        ? authUserId
        : (ref.read(permissionsProvider).valueOrNull?.userId ?? 0);

    final existingFloorNames = freshLookups.floors
        .map((f) => f.floorName)
        .where((n) => n.trim().isNotEmpty)
        .toList();
    final existingCategories = freshLookups.roomTypes
        .map(
          (rt) => PropertyRoomCategory(
            categoryId: '${rt.roomTypeId}',
            name: rt.roomTypeName,
            capacity: rt.capacity,
            baseRateInr: rt.defaultRent,
            isAc: rt.isAc,
          ),
        )
        .toList();

    showPropertySetupHubSheet(
      context: context,
      propertyName: (activeProperty?.propertyName.isNotEmpty ?? false)
          ? activeProperty!.propertyName
          : subType.displayLabel,
      propertyTypeLabel: subType.displayLabel,
      subType: subType,
      initialFloorCount: existingFloorNames.isNotEmpty
          ? existingFloorNames.length
          : 3,
      initialFloors: existingFloorNames,
      initialCategories: existingCategories,
      floorsLocked: latestState.rooms.isNotEmpty,
      onOpenRooms: () => _openAddRoomSheet(propertyId, ref.read(roomsNotifierProvider)),
      onOpenStaff: () => context.push('/staff'),
      onFloorsSaved: (floors) async {
        if (propertyId <= 0) return;
        var liveRoomsState = ref.read(roomsNotifierProvider);
        if (!liveRoomsState.hasLoaded ||
            liveRoomsState.propertyId != propertyId) {
          await ref
              .read(roomsNotifierProvider.notifier)
              .loadBoard(
                propertyId: propertyId,
                isRefresh: true,
                reloadLookups: false,
              );
          liveRoomsState = ref.read(roomsNotifierProvider);
        }
        if (!mounted) return;

        // Phase 0.5 floor lock (`BUG-08`): fail closed when room inventory cannot
        // be verified or when any room already exists on this property.
        if (!liveRoomsState.hasLoaded ||
            liveRoomsState.propertyId != propertyId ||
            liveRoomsState.errorMessage != null) {
          _showSnack(
            'Could not verify existing rooms right now. Floors were not modified to protect room-floor links.',
            isError: true,
          );
          return;
        }
        if (liveRoomsState.rooms.isNotEmpty) {
          _showSnack(
            'Floors are locked while rooms exist on this property to preserve room-floor links.',
          );
          return;
        }

        final err = await ref
            .read(roomsNotifierProvider.notifier)
            .saveFloors(
              propertyId: propertyId,
              userId: userId,
              floorNames: floors,
            );
        if (!mounted) return;
        _showSnack(
          err ?? '${floors.length} floors saved for your property.',
          isError: err != null,
        );
      },
      onCategoryAdded: (cat) async {
        if (propertyId <= 0) return false;
        final res = await ref
            .read(roomsNotifierProvider.notifier)
            .createRoomType(
              propertyId: propertyId,
              roomTypeName: cat.name,
              createdBy: userId,
            );
        if (!mounted) return res.error == null;
        _showSnack(
          res.error ?? 'Room category "${cat.name}" saved.',
          isError: res.error != null,
        );
        return res.error == null;
      },
    );
  }

  Future<void> _openAddRoomSheet(int propertyId, RoomsState state) async {
    final freshLookups = propertyId > 0
        ? await ref
              .read(roomsNotifierProvider.notifier)
              .ensureLookupsLoaded(propertyId: propertyId)
        : state.lookups;
    if (!mounted) return;
    final latestState = ref.read(roomsNotifierProvider);

    final subscription = ref.read(propertySubscriptionProvider).valueOrNull;
    if (subscription != null &&
        subscription.isAtRoomLimit(latestState.rooms.length)) {
      final next = subscription.nextUpgradePlan;
      final nextHint = next != null && next.maxRooms != null
          ? ' Upgrade to ${next.planName} to unlock up to ${next.maxRooms} rooms.'
          : ' Upgrade your subscription plan to add more rooms.';
      await _openPlanComparison(
        subscription,
        latestState,
        blockedReason:
            'Your ${subscription.planName} plan allows up to ${subscription.maxRooms} rooms (${latestState.rooms.length} already used).$nextHint',
      );
      return;
    }

    final authUserId = ref.read(authNotifierProvider).user.userId;
    final userId = authUserId > 0
        ? authUserId
        : (ref.read(permissionsProvider).valueOrNull?.userId ?? 0);
    final propertyType = ref.read(activePropertyTypeProvider);
    final existingNumbers = latestState.rooms
        .map((r) => r.roomNumber.trim().toLowerCase())
        .toSet();

    await showRoomEditorSheet(
      context: context,
      propertyId: propertyId,
      lookups: freshLookups,
      createdByUserId: userId,
      isHostelOrPg: propertyType.usesBedLevelOccupancy,
      existingRoomNumbers: existingNumbers,
      onReloadLookups: () => ref
          .read(roomsNotifierProvider.notifier)
          .ensureLookupsLoaded(propertyId: propertyId, forceRefresh: true),
      onQuickCreateFloors: (floorNames) async {
        // Respect Phase 0.5 floor lock when rooms already exist.
        final current = ref.read(roomsNotifierProvider);
        if (current.rooms.isNotEmpty) {
          _showSnack(
            'Floors are locked while rooms exist on this property.',
          );
          return null;
        }
        final err = await ref
            .read(roomsNotifierProvider.notifier)
            .saveFloors(
              propertyId: propertyId,
              userId: userId,
              floorNames: floorNames,
            );
        if (err != null) return null;
        return ref.read(roomsNotifierProvider).lookups;
      },
      onQuickCreateRoomType: (typeName) async {
        final res = await ref
            .read(roomsNotifierProvider.notifier)
            .createRoomType(
              propertyId: propertyId,
              roomTypeName: typeName,
              createdBy: userId,
            );
        return (
          roomTypeId: res.roomTypeId,
          lookups: res.error == null
              ? ref.read(roomsNotifierProvider).lookups
              : null,
          error: res.error,
        );
      },
      onSave: (payload) async {
        final err = await ref
            .read(roomsNotifierProvider.notifier)
            .saveRoom(payload);
        if (err == null) {
          _showSnack('Room ${payload.roomNumber} created.');
        }
        return err;
      },
    );
  }

  Future<void> _openBedEditor(
    int propertyId,
    RoomItemDto room,
    RoomMasterLookupsDto lookups, {
    BedItemDto? existingBed,
  }) async {
    if (existingBed == null) {
      final roomsState = ref.read(roomsNotifierProvider);
      final subscription = ref.read(propertySubscriptionProvider).valueOrNull;
      if (subscription != null &&
          subscription.isAtBedLimit(roomsState.totalBedsCount)) {
        final next = subscription.nextUpgradePlan;
        final nextHint = next != null && next.maxBeds != null
            ? ' Upgrade to ${next.planName} to unlock up to ${next.maxBeds} beds.'
            : ' Upgrade your subscription plan to add more beds.';
        await _openPlanComparison(
          subscription,
          roomsState,
          blockedReason:
              'Your ${subscription.planName} plan allows up to ${subscription.maxBeds} beds (${roomsState.totalBedsCount} active).$nextHint',
        );
        return;
      }
    }

    await showBedEditorSheet(
      context: context,
      propertyId: propertyId,
      room: room,
      lookups: lookups,
      existingBed: existingBed,
      onSave: (payload) async {
        final err = await ref
            .read(roomsNotifierProvider.notifier)
            .saveBed(payload);
        if (err == null) {
          _showSnack(
            existingBed == null
                ? 'Bed ${payload.bedNumber} added.'
                : 'Bed ${payload.bedNumber} updated.',
          );
        }
        return err;
      },
    );
  }

  Future<void> _handleBedTap(
    int propertyId,
    RoomItemDto room,
    BedItemDto bed,
    RoomMasterLookupsDto lookups,
  ) async {
    await showBedActionSheet(
      context: context,
      room: room,
      bed: bed,
      showManagementActions: true,
      onCheckIn: () {
        context.go('/bookings/check-in?roomId=${room.roomId}&bedId=${bed.bedId}');
      },
      onViewRoomDetails: () {
        context.push('/rooms/${room.roomId}');
      },
      onCollectRent: () {
        context.go('/finance?tab=dues');
      },
      onCheckOut: () {
        context.go(
          '/bookings?roomId=${room.roomId}&bedId=${bed.bedId}&action=checkout',
        );
      },
      onEditBed: () {
        _openBedEditor(propertyId, room, lookups, existingBed: bed);
      },
      onArchiveBed: () async {
        final confirmed = await showArchiveConfirmDialog(
          context: context,
          title: 'Archive Bed ${bed.bedNumber}?',
          message:
              'This bed will be softly archived and removed from active inventory. Existing historical records remain intact.',
        );
        if (!confirmed || !mounted) return;
        final err = await ref
            .read(roomsNotifierProvider.notifier)
            .deleteBed(propertyId: propertyId, bedId: bed.bedId);
        if (err != null) {
          _showSnack(err, isError: true);
        } else {
          _showSnack('Bed ${bed.bedNumber} archived.');
        }
      },
      onMarkVacant: bed.status == BedStatus.maintenance
          ? () async {
              final err = await ref
                  .read(roomsNotifierProvider.notifier)
                  .saveBed(
                    UpsertBedPayload(
                      bedId: bed.bedId,
                      propertyId: propertyId,
                      roomId: room.roomId,
                      bedNumber: bed.bedNumber,
                      bedTypeId: bed.bedTypeId,
                      monthlyRent: bed.monthlyRent,
                      status: BedStatus.vacant,
                      notes: bed.notes,
                    ),
                  );
              if (err != null) {
                _showSnack(err, isError: true);
              } else {
                _showSnack('Bed ${bed.bedNumber} is now marked Vacant.');
              }
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final roomsState = ref.watch(roomsNotifierProvider);
    final activeProperty = ref.watch(activePropertyProvider);
    final activePropertyId =
        widget.propertyId > 0
            ? widget.propertyId
            : (ref.watch(activePropertyIdProvider) ?? 0);
    final propertyType = ref.watch(activePropertyTypeProvider);
    final subscriptionAsync = ref.watch(propertySubscriptionProvider);
    final subscriptionSnapshot = subscriptionAsync.valueOrNull;
    final isBedLevel = propertyType.usesBedLevelOccupancy;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvas = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final floors = roomsState.effectiveFloors;
    final filteredRooms = roomsState.filteredRooms;

    final pageTitle = switch (propertyType) {
      PropertyType.hostel => 'Manage Rooms & Beds',
      PropertyType.hotel => 'Manage Rooms',
      PropertyType.stay => 'Manage Units',
    };
    final addButtonLabel = propertyType == PropertyType.stay
        ? 'Add Unit'
        : 'Add Room';
    final searchHint = switch (propertyType) {
      PropertyType.hostel => 'Search room number, bed code, or resident...',
      PropertyType.hotel => 'Search room number, suite type, or guest...',
      PropertyType.stay => 'Search tent, cabin, villa unit, or guest...',
    };

    int wholeVacant = 0;
    int wholeOccupied = 0;
    int wholeNotice = 0;
    int wholeMaint = 0;
    if (!isBedLevel) {
      for (final r in roomsState.rooms) {
        if (r.beds.any((b) => b.status == BedStatus.occupied)) {
          wholeOccupied++;
        } else if (r.beds.any((b) => b.status == BedStatus.notice)) {
          wholeNotice++;
        } else if (r.beds.isNotEmpty &&
            r.beds.every((b) => b.status == BedStatus.maintenance)) {
          wholeMaint++;
        } else {
          wholeVacant++;
        }
      }
    }

    final headerSurface = isDark ? AppColors.darkSurface : Colors.white;
    final headerBorder = isDark
        ? AppColors.darkSeparator
        : const Color(0xFFE2E8F0);

    return ConnectivityGuard(
      child: Scaffold(
        key: const Key('manage_rooms_beds_page'),
        backgroundColor: canvas,
        body: Column(
          children: [
            Container(
              color: headerSurface,
              height: MediaQuery.of(context).padding.top,
            ),
            Expanded(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  CupertinoSliverRefreshControl(onRefresh: _refresh),

                  // Setup Management Header with Back, Search, Floors/Types Setup, and + Add Room
                  SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      decoration: BoxDecoration(
                        color: headerSurface,
                        border: Border(
                          bottom: BorderSide(color: headerBorder, width: 1),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              GestureDetector(
                                key: const Key('manage_rooms_back_button'),
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  context.safePop(fallbackRoute: '/properties');
                                },
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  margin: const EdgeInsets.only(right: 10),
                                  decoration: AppShapes.decoration(
                                    color: isDark
                                        ? AppColors.darkElevatedSurface
                                        : const Color(0xFFF8FAFC),
                                    radius: 12,
                                    borderColor: headerBorder,
                                  ),
                                  child: Icon(
                                    CupertinoIcons.chevron_back,
                                    size: 18,
                                    color: primaryText,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pageTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.5,
                                        color: primaryText,
                                      ),
                                    ),
                                    if (activeProperty != null)
                                      Text(
                                        '${activeProperty.propertyName} · ${propertyType.operationalBadge}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                          color: secondaryText,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              RoomHeaderIconButton(
                                icon: _showSearch
                                    ? CupertinoIcons.xmark
                                    : CupertinoIcons.search,
                                tooltip: 'Search inventory',
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _showSearch = !_showSearch;
                                    if (!_showSearch) {
                                      _searchController.clear();
                                      ref
                                          .read(roomsNotifierProvider.notifier)
                                          .setSearchQuery('');
                                    }
                                  });
                                },
                              ),
                              const SizedBox(width: 8),
                              PermissionGate(
                                menuKey: 'assets.rooms',
                                action: PermissionActionType.edit,
                                hideWhenLocked: true,
                                child: RoomHeaderIconButton(
                                  key: const Key('manage_rooms_setup_button'),
                                  icon: CupertinoIcons.layers_alt,
                                  tooltip: 'Floors & room types setup',
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    _openFloorsAndTypesSetup(
                                      activePropertyId,
                                      roomsState,
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              PermissionGate(
                                menuKey: 'assets.rooms',
                                action: PermissionActionType.create,
                                hideWhenLocked: true,
                                child: GestureDetector(
                                  key: const Key('manage_rooms_add_room_button'),
                                  onTap: activePropertyId > 0
                                      ? () {
                                          HapticFeedback.lightImpact();
                                          _openAddRoomSheet(
                                            activePropertyId,
                                            roomsState,
                                          );
                                        }
                                      : null,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 9,
                                    ),
                                    decoration: ShapeDecoration(
                                      gradient: AppColors.brandRoseGradient,
                                      shape: AppShapes.chip(),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          CupertinoIcons.plus,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          addButtonLabel,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Expandable Search Bar
                  if (_showSearch)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                        child: IosG2TextField(
                          controller: _searchController,
                          hintText: searchHint,
                          prefixIcon: CupertinoIcons.search,
                          onChanged: (q) => ref
                              .read(roomsNotifierProvider.notifier)
                              .setSearchQuery(q),
                        ),
                      ),
                    ),

                  // Live Subscription Plan & Room/Bed Capacity Meter (Management-only)
                  if (subscriptionSnapshot != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                        child: SubscriptionQuotaBanner(
                          key: const Key('manage_rooms_quota_banner'),
                          snapshot: subscriptionSnapshot,
                          liveRoomCount: roomsState.rooms.length,
                          liveBedCount: roomsState.totalBedsCount,
                          onComparePlans: () => _openPlanComparison(
                            subscriptionSnapshot,
                            roomsState,
                          ),
                        ),
                      ),
                    ),

                  // Compact Occupancy Summary Strip
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                      child: RoomOccupancySummaryStrip(
                        total: isBedLevel
                            ? roomsState.totalBedsCount
                            : roomsState.rooms.length,
                        vacant: isBedLevel
                            ? roomsState.vacantBedsCount
                            : wholeVacant,
                        occupied: isBedLevel
                            ? roomsState.occupiedBedsCount
                            : wholeOccupied,
                        notice: isBedLevel
                            ? roomsState.noticeBedsCount
                            : wholeNotice,
                        maintenance: isBedLevel
                            ? roomsState.maintenanceBedsCount
                            : wholeMaint,
                        vacantLabel: isBedLevel ? 'Vacant' : 'Avail.',
                        selectedStatus: roomsState.selectedStatus,
                        onSelectStatus: (status) {
                          HapticFeedback.selectionClick();
                          ref
                              .read(roomsNotifierProvider.notifier)
                              .selectStatus(status);
                        },
                      ),
                    ),
                  ),

                  // Horizontal Scrollable G2 Floor Switcher Tabs
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          RoomFloorPillTab(
                            label: 'All Floors',
                            count: roomsState.rooms.length,
                            selected:
                                roomsState.selectedFloorId == null &&
                                roomsState.selectedFloorName == null,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              ref
                                  .read(roomsNotifierProvider.notifier)
                                  .selectFloor(null);
                            },
                          ),
                          for (final floor in floors)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: RoomFloorPillTab(
                                label: floor.floorName,
                                selected:
                                    (roomsState.selectedFloorId != null &&
                                        roomsState.selectedFloorId ==
                                            floor.floorId) ||
                                    (roomsState.selectedFloorName != null &&
                                        roomsState.selectedFloorName!
                                                .toLowerCase() ==
                                            floor.floorName.toLowerCase()),
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  ref
                                      .read(roomsNotifierProvider.notifier)
                                      .selectFloor(floor);
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Status Filter Chips
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            RoomStatusFilterChip(
                              label: 'All',
                              selected: roomsState.selectedStatus == null,
                              accent: primaryText,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                ref
                                    .read(roomsNotifierProvider.notifier)
                                    .selectStatus(null);
                              },
                            ),
                            for (final status in BedStatus.values)
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: RoomStatusFilterChip(
                                  label: status.label,
                                  selected: roomsState.selectedStatus == status,
                                  accent: BedStatusStyle.of(
                                    status,
                                    isDark: isDark,
                                  ).accent,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    ref
                                        .read(roomsNotifierProvider.notifier)
                                        .selectStatus(status);
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Error Banner
                  if (roomsState.errorMessage != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: IosG2Card(
                          padding: const EdgeInsets.all(14),
                          backgroundColor: AppColors.appleRed.withValues(
                            alpha: isDark ? 0.16 : 0.08,
                          ),
                          borderColor: AppColors.appleRed.withValues(
                            alpha: 0.35,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                CupertinoIcons.exclamationmark_triangle_fill,
                                color: AppColors.appleRed,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  roomsState.errorMessage!,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.appleRed,
                                  ),
                                ),
                              ),
                              CupertinoButton(
                                padding: EdgeInsets.zero,
                                onPressed: _refresh,
                                child: const Text(
                                  'Retry',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.brandRose,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Room & Bed Setup List
                  if (roomsState.isLoading && !roomsState.hasLoaded)
                    const SliverPadding(
                      padding: EdgeInsets.fromLTRB(16, 4, 16, 28),
                      sliver: SliverToBoxAdapter(child: RoomsSkeletonLoader()),
                    )
                  else if (filteredRooms.isEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
                      sliver: SliverToBoxAdapter(
                        child: IosG2Card(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: AppShapes.decoration(
                                  color: AppColors.brandRose.withValues(
                                    alpha: isDark ? 0.20 : 0.10,
                                  ),
                                  radius: 18,
                                ),
                                child: const Icon(
                                  CupertinoIcons.bed_double_fill,
                                  size: 26,
                                  color: AppColors.brandRose,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                roomsState.rooms.isEmpty
                                    ? 'No Rooms Added Yet'
                                    : 'No Matching Rooms or Beds',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: primaryText,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                roomsState.rooms.isEmpty
                                    ? 'Start building your property floor map by adding rooms and assigning beds.'
                                    : 'Try switching floors or clearing your active status and search filters.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.4,
                                  color: secondaryText,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (roomsState.rooms.isEmpty)
                                PermissionGate(
                                  menuKey: 'assets.rooms',
                                  action: PermissionActionType.create,
                                  hideWhenLocked: true,
                                  child: IosG2Button(
                                    label: 'Add First Room',
                                    leadingIcon: CupertinoIcons.plus,
                                    onPressed: activePropertyId > 0
                                        ? () => _openAddRoomSheet(
                                            activePropertyId,
                                            roomsState,
                                          )
                                        : null,
                                  ),
                                )
                              else
                                IosG2Button(
                                  label: 'Clear Filters',
                                  variant: IosG2ButtonVariant.secondary,
                                  onPressed: () {
                                    _searchController.clear();
                                    final notifier = ref.read(
                                      roomsNotifierProvider.notifier,
                                    );
                                    notifier.selectFloor(null);
                                    notifier.selectStatus(null);
                                    notifier.setSearchQuery('');
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
                      sliver: SliverList.separated(
                        itemCount: filteredRooms.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final room = filteredRooms[index];
                          return RoomFloorCard(
                                room: room,
                                propertyType: propertyType,
                                isManagementMode: true,
                                onRoomTap: () =>
                                    context.push('/rooms/${room.roomId}'),
                                onBedTap: (bed) => _handleBedTap(
                                  activePropertyId,
                                  room,
                                  bed,
                                  roomsState.lookups,
                                ),
                                onAddBedTap: () => _openBedEditor(
                                  activePropertyId,
                                  room,
                                  roomsState.lookups,
                                ),
                                onBookWholeUnitTap: !isBedLevel
                                    ? () {
                                        final vacantBed = room.beds
                                            .where(
                                              (b) => b.status == BedStatus.vacant,
                                            )
                                            .firstOrNull;
                                        final bedQuery = vacantBed != null
                                            ? '&bedId=${vacantBed.bedId}'
                                            : '';
                                        context.push(
                                          '/bookings/check-in?roomId=${room.roomId}$bedQuery',
                                        );
                                      }
                                    : null,
                              )
                              .animate()
                              .fadeIn(
                                duration: 240.ms,
                                delay: Duration(
                                  milliseconds: (index * 35).clamp(0, 180),
                                ),
                              )
                              .slideY(begin: 0.03, end: 0, duration: 240.ms);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
