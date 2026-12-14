import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../bookings/presentation/pages/bookings_page.dart';
import '../../../bookings/presentation/widgets/bookings_segment_bar.dart';
import '../../application/rooms_notifier.dart';
import '../../infrastructure/dtos/room_bed_dtos.dart';
import '../widgets/bed_action_sheets.dart';
import '../widgets/bed_status_style.dart';
import '../widgets/room_board_controls.dart';
import '../widgets/room_floor_card.dart';
import '../widgets/rooms_skeleton_loader.dart';

/// Live Bed / Room / Unit Occupancy Board embedded under `/bookings?view=board`
/// (`Decision #2`, `Decision #3`).
///
/// Strictly daily occupancy operations ONLY:
/// - Live occupancy summary strip, floor & status filters, search, pull-to-refresh
/// - Permission-gated bed actions (Check-In / Collect Rent / Check-Out / View Details)
/// - Small Owner-only `"Manage rooms"` link -> `/properties/:propertyId/rooms`
/// - Zero `+ Add Room`, zero `+ Bed`, zero `SubscriptionQuotaBanner`, and zero
///   plan-upgrade sheets (all inventory setup lives on `ManageRoomsBedsPage`).
class VisualBedMapPage extends ConsumerStatefulWidget {
  final bool showSegmentBar;

  const VisualBedMapPage({super.key, this.showSegmentBar = true});

  @override
  ConsumerState<VisualBedMapPage> createState() => _VisualBedMapPageState();
}

class _VisualBedMapPageState extends ConsumerState<VisualBedMapPage> {
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    HapticFeedback.lightImpact();
    final propertyId = ref.read(activePropertyIdProvider);
    if (propertyId != null && propertyId > 0) {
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

  Future<void> _handleBedTap(
    int propertyId,
    RoomItemDto room,
    BedItemDto bed,
  ) async {
    await showBedActionSheet(
      context: context,
      room: room,
      bed: bed,
      showManagementActions: false,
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
    final activePropertyId = ref.watch(activePropertyIdProvider) ?? 0;
    final propertyType = ref.watch(activePropertyTypeProvider);
    final permissions = ref.watch(permissionsProvider).valueOrNull;
    final isOwner = permissions?.isOwner ?? false;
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
      PropertyType.hostel => 'Live Beds Board',
      PropertyType.hotel => 'Live Rooms Board',
      PropertyType.stay => 'Live Units Board',
    };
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
        key: const Key('live_occupancy_board_page'),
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

                  // Live Board Header (search + Owner-only "Manage rooms" link)
                  SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      decoration: BoxDecoration(
                        color: headerSurface,
                        border: Border(
                          bottom: BorderSide(color: headerBorder, width: 1),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pageTitle,
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.6,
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
                          if (isOwner && activePropertyId > 0) ...[
                            GestureDetector(
                              key: const Key('board_manage_rooms_link'),
                              onTap: () {
                                HapticFeedback.lightImpact();
                                context.push(
                                  '/properties/$activePropertyId/rooms',
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: AppShapes.decoration(
                                  color: isDark
                                      ? AppColors.darkElevatedSurface
                                      : const Color(0xFFF8FAFC),
                                  radius: 11,
                                  borderColor: headerBorder,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      CupertinoIcons.slider_horizontal_3,
                                      size: 14,
                                      color: AppColors.brandRose,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      'Manage rooms',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: primaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          RoomHeaderIconButton(
                            icon: _showSearch
                                ? CupertinoIcons.xmark
                                : CupertinoIcons.search,
                            tooltip: 'Search occupancy board',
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
                        ],
                      ),
                    ),
                  ),

                  // Bookings tab segmented switcher (`Board | Bookings | Residents`)
                  if (widget.showSegmentBar)
                    const SliverToBoxAdapter(
                      child: BookingsSegmentBar(
                        activeView: BookingsRouteView.board,
                      ),
                    ),

                  // Expandable Search Bar
                  if (_showSearch)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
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

                  // Live Occupancy Map Content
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
                                    ? 'No Rooms Configured Yet'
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
                                    ? (isOwner
                                          ? 'Set up rooms, floors, and beds from Manage Rooms & Beds.'
                                          : 'Ask your property owner to configure rooms for this property.')
                                    : 'Try switching floors or clearing your active status and search filters.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.4,
                                  color: secondaryText,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (roomsState.rooms.isEmpty &&
                                  isOwner &&
                                  activePropertyId > 0)
                                IosG2Button(
                                  label: 'Manage Rooms & Beds',
                                  leadingIcon:
                                      CupertinoIcons.slider_horizontal_3,
                                  onPressed: () => context.push(
                                    '/properties/$activePropertyId/rooms',
                                  ),
                                )
                              else if (roomsState.rooms.isNotEmpty)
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
                                isManagementMode: false,
                                onRoomTap: () =>
                                    context.push('/rooms/${room.roomId}'),
                                onBedTap: (bed) => _handleBedTap(
                                  activePropertyId,
                                  room,
                                  bed,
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
