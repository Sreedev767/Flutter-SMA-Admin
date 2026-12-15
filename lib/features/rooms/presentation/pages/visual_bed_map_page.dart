import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design/design.dart';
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
    final c = context.designColors;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? c.danger.accent : c.success.accent,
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
        context.go(
          '/bookings/check-in?roomId=${room.roomId}&bedId=${bed.bedId}',
        );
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
    final c = context.designColors;
    final roomsState = ref.watch(roomsNotifierProvider);
    final activeProperty = ref.watch(activePropertyProvider);
    final activePropertyId = ref.watch(activePropertyIdProvider) ?? 0;
    final propertyType = ref.watch(activePropertyTypeProvider);
    final permissionsAsync = ref.watch(permissionsProvider);
    final permissions = permissionsAsync.valueOrNull;
    final isOwner = permissions?.isOwner ?? false;
    final isBedLevel = propertyType.usesBedLevelOccupancy;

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

    return ConnectivityGuard(
      customSkeleton: SingleChildScrollView(
        child: MaxWidthContainer.data(
          padding: const EdgeInsets.all(DesignSpacing.s16),
          child: Column(
            children: [
              OfflineState(onRetry: _refresh),
              const SizedBox(height: DesignSpacing.s16),
              const RoomsSkeletonLoader(),
            ],
          ),
        ),
      ),
      child: Scaffold(
        key: const Key('live_occupancy_board_page'),
        backgroundColor: c.background,
        body: Column(
          children: [
            TopLevelHeader(
              title: pageTitle,
              subtitle: activeProperty != null
                  ? '${activeProperty.propertyName} · ${propertyType.operationalBadge}'
                  : null,
              actions: [
                if (isOwner && activePropertyId > 0) ...[
                  AppButton(
                    key: const Key('board_manage_rooms_link'),
                    label: 'Manage rooms',
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.compact,
                    leadingIcon: CupertinoIcons.slider_horizontal_3,
                    onPressed: () {
                      context.push('/properties/$activePropertyId/rooms');
                    },
                  ),
                  const SizedBox(width: DesignSpacing.s4),
                ],
                RoomHeaderIconButton(
                  icon: _showSearch
                      ? CupertinoIcons.xmark
                      : CupertinoIcons.search,
                  tooltip: 'Search occupancy board',
                  onTap: () {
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
            Expanded(
              child: permissionsAsync.hasError
                  ? MaxWidthContainer.data(
                      padding: const EdgeInsets.all(DesignSpacing.s16),
                      child: PermissionDeniedState(
                        title: 'Access Restricted',
                        message:
                            'Unable to verify your permissions for the live occupancy board. Please refresh and try again.',
                        onRetry: () => ref.invalidate(permissionsProvider),
                      ),
                    )
                  : CustomScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      slivers: [
                        CupertinoSliverRefreshControl(onRefresh: _refresh),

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
                            child: MaxWidthContainer.data(
                              padding: const EdgeInsets.fromLTRB(
                                DesignSpacing.s16,
                                DesignSpacing.s8,
                                DesignSpacing.s16,
                                DesignSpacing.s4,
                              ),
                              child: AppTextField(
                                key: const Key('board_search_field'),
                                controller: _searchController,
                                hintText: searchHint,
                                prefixIcon: CupertinoIcons.search,
                                showClearButton: true,
                                onChanged: (q) => ref
                                    .read(roomsNotifierProvider.notifier)
                                    .setSearchQuery(q),
                                onCleared: () => ref
                                    .read(roomsNotifierProvider.notifier)
                                    .setSearchQuery(''),
                              ),
                            ),
                          ),

                        // Compact Occupancy Summary Strip
                        SliverToBoxAdapter(
                          child: MaxWidthContainer.data(
                            padding: const EdgeInsets.fromLTRB(
                              DesignSpacing.s16,
                              DesignSpacing.s12,
                              DesignSpacing.s16,
                              DesignSpacing.s4,
                            ),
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
                                ref
                                    .read(roomsNotifierProvider.notifier)
                                    .selectStatus(status);
                              },
                            ),
                          ),
                        ),

                        // Horizontal Scrollable G2 Floor Switcher Tabs
                        SliverToBoxAdapter(
                          child: MaxWidthContainer.data(
                            applyHorizontalGutter: false,
                            child: SizedBox(
                              height: 52,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: DesignSpacing.s16,
                                ),
                                children: [
                                  RoomFloorPillTab(
                                    label: 'All Floors',
                                    count: roomsState.rooms.length,
                                    selected:
                                        roomsState.selectedFloorId == null &&
                                        roomsState.selectedFloorName == null,
                                    onTap: () {
                                      ref
                                          .read(roomsNotifierProvider.notifier)
                                          .selectFloor(null);
                                    },
                                  ),
                                  for (final floor in floors)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        left: DesignSpacing.s8,
                                      ),
                                      child: RoomFloorPillTab(
                                        label: floor.floorName,
                                        selected:
                                            (roomsState.selectedFloorId !=
                                                    null &&
                                                roomsState.selectedFloorId ==
                                                    floor.floorId) ||
                                            (roomsState.selectedFloorName !=
                                                    null &&
                                                roomsState.selectedFloorName!
                                                        .toLowerCase() ==
                                                    floor.floorName
                                                        .toLowerCase()),
                                        onTap: () {
                                          ref
                                              .read(
                                                roomsNotifierProvider.notifier,
                                              )
                                              .selectFloor(floor);
                                        },
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Status Filter Chips
                        SliverToBoxAdapter(
                          child: MaxWidthContainer.data(
                            applyHorizontalGutter: false,
                            padding: const EdgeInsets.fromLTRB(
                              DesignSpacing.s16,
                              DesignSpacing.s4,
                              DesignSpacing.s16,
                              DesignSpacing.s8,
                            ),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  RoomStatusFilterChip(
                                    label: 'All',
                                    selected: roomsState.selectedStatus == null,
                                    accent: c.textPrimary,
                                    selectedForeground: c.textPrimary,
                                    selectedBackground: c.surfaceSecondary,
                                    selectedBorder: c.borderStrong,
                                    onTap: () {
                                      ref
                                          .read(roomsNotifierProvider.notifier)
                                          .selectStatus(null);
                                    },
                                  ),
                                  for (final status in BedStatus.values)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        left: DesignSpacing.s8,
                                      ),
                                      child: Builder(
                                        builder: (context) {
                                          final style =
                                              BedStatusStyle.fromTokens(
                                                status,
                                                c,
                                              );
                                          return RoomStatusFilterChip(
                                            label: status.label,
                                            selected:
                                                roomsState.selectedStatus ==
                                                status,
                                            accent: style.accent,
                                            selectedForeground:
                                                style.foreground,
                                            selectedBackground:
                                                style.surfaceTint,
                                            selectedBorder: style.borderTint,
                                            onTap: () {
                                              ref
                                                  .read(
                                                    roomsNotifierProvider
                                                        .notifier,
                                                  )
                                                  .selectStatus(status);
                                            },
                                          );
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
                            child: MaxWidthContainer.data(
                              padding: const EdgeInsets.fromLTRB(
                                DesignSpacing.s16,
                                0,
                                DesignSpacing.s16,
                                DesignSpacing.s12,
                              ),
                              child: ErrorState(
                                title: 'Could not load occupancy board',
                                message: roomsState.errorMessage!,
                                retryLabel: 'Retry',
                                onRetry: _refresh,
                              ),
                            ),
                          ),

                        // Live Occupancy Map Content
                        if (roomsState.isLoading && !roomsState.hasLoaded)
                          const SliverToBoxAdapter(
                            child: MaxWidthContainer.data(
                              padding: EdgeInsets.fromLTRB(
                                DesignSpacing.s16,
                                DesignSpacing.s4,
                                DesignSpacing.s16,
                                DesignSpacing.s24,
                              ),
                              child: RoomsSkeletonLoader(),
                            ),
                          )
                        else if (filteredRooms.isEmpty &&
                            roomsState.errorMessage == null)
                          SliverToBoxAdapter(
                            child: MaxWidthContainer.data(
                              padding: const EdgeInsets.fromLTRB(
                                DesignSpacing.s16,
                                DesignSpacing.s16,
                                DesignSpacing.s16,
                                DesignSpacing.s32,
                              ),
                              child: EmptyState(
                                icon: CupertinoIcons.bed_double_fill,
                                title: roomsState.rooms.isEmpty
                                    ? 'No Rooms Configured Yet'
                                    : 'No Matching Rooms or Beds',
                                message: roomsState.rooms.isEmpty
                                    ? (isOwner
                                          ? 'Set up rooms, floors, and beds from Manage Rooms & Beds.'
                                          : 'Ask your property owner to configure rooms for this property.')
                                    : 'Try switching floors or clearing your active status and search filters.',
                                actionLabel:
                                    roomsState.rooms.isEmpty &&
                                        isOwner &&
                                        activePropertyId > 0
                                    ? 'Manage Rooms & Beds'
                                    : (roomsState.rooms.isNotEmpty
                                          ? 'Clear Filters'
                                          : null),
                                actionIcon: roomsState.rooms.isEmpty
                                    ? CupertinoIcons.slider_horizontal_3
                                    : CupertinoIcons.xmark_circle,
                                onAction:
                                    roomsState.rooms.isEmpty &&
                                        isOwner &&
                                        activePropertyId > 0
                                    ? () => context.push(
                                        '/properties/$activePropertyId/rooms',
                                      )
                                    : (roomsState.rooms.isNotEmpty
                                          ? () {
                                              _searchController.clear();
                                              final notifier = ref.read(
                                                roomsNotifierProvider.notifier,
                                              );
                                              notifier.selectFloor(null);
                                              notifier.selectStatus(null);
                                              notifier.setSearchQuery('');
                                            }
                                          : null),
                              ),
                            ),
                          )
                        else if (filteredRooms.isNotEmpty)
                          SliverPadding(
                            padding: const EdgeInsets.only(
                              top: DesignSpacing.s4,
                              bottom: DesignSpacing.s32,
                            ),
                            sliver: SliverList.separated(
                              itemCount: filteredRooms.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: DesignSpacing.s12),
                              itemBuilder: (context, index) {
                                final room = filteredRooms[index];
                                return MaxWidthContainer.data(
                                  child: RoomFloorCard(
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
                                                  (b) =>
                                                      b.status ==
                                                      BedStatus.vacant,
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
                                  ),
                                );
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
