import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design/design.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../../core/validation/domain/form_validators.dart';
import '../../infrastructure/dtos/room_bed_dtos.dart';
import 'bed_status_style.dart';

/// Bijective base-26 alphabetic label generator for beds (`DS-08` fix).
///
/// Prevents ASCII overflow past `'Z'` (`[`, `\`, `]`) when a dormitory room
/// has 26+ beds: `0 -> A`, `25 -> Z`, `26 -> AA`, `27 -> AB`, `51 -> AZ`,
/// `52 -> BA`, `701 -> ZZ`, `702 -> AAA`.
String bedIndexToAlphaLabel(int index) {
  if (index < 0) return 'A';
  var n = index;
  final chars = <int>[];
  do {
    chars.add(65 + (n % 26));
    n = (n ~/ 26) - 1;
  } while (n >= 0);
  return String.fromCharCodes(chars.reversed);
}

/// Shows a crisp Apple HIG G2 confirmation dialog before soft-deleting a Room or Bed.
Future<bool> showArchiveConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'Archive',
}) async {
  final result = await showCupertinoDialog<bool>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(title),
      content: Padding(
        padding: const EdgeInsets.only(top: DesignSpacing.s8),
        child: Text(message),
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () {
            HapticFeedback.mediumImpact();
            Navigator.of(ctx).pop(true);
          },
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// 1-Tap Bed Action Bottom Sheet (`BottomSheetScaffold`).
/// Adapts actions cleanly to Vacant, Occupied / Notice, and Maintenance states.
/// Pass [onViewRoomDetails] as `null` when already inside `RoomDetailsPage` (`BUG-24`).
/// Pass [showManagementActions] as `false` on the daily Bookings Board so
/// Edit/Archive setup actions stay exclusively in Manage Rooms & Beds (`Decision #3`).
Future<void> showBedActionSheet({
  required BuildContext context,
  required RoomItemDto room,
  required BedItemDto bed,
  required VoidCallback onCheckIn,
  VoidCallback? onViewRoomDetails,
  required VoidCallback onCollectRent,
  required VoidCallback onCheckOut,
  VoidCallback? onEditBed,
  Future<void> Function()? onArchiveBed,
  Future<void> Function()? onMarkVacant,
  bool showManagementActions = true,
}) {
  final tariff = bed.monthlyRent > 0 ? bed.monthlyRent : room.monthlyRent;

  return showDesignBottomSheet<void>(
    context: context,
    title: 'Bed ${bed.bedNumber} · Room ${room.roomNumber}',
    subtitle: '${room.floorName} · ${bed.bedTypeName}',
    bodyBuilder: (sheetCtx) {
      final c = sheetCtx.designColors;
      final t = sheetCtx.designText;
      final style = BedStatusStyle.fromTokens(bed.status, c);

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Status & Tariff summary card
          Container(
            padding: const EdgeInsets.all(DesignSpacing.s12),
            decoration: DesignRadii.decoration(
              color: c.surfaceSecondary,
              radius: DesignRadii.tile,
              borderColor: style.borderTint,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: DesignRadii.decoration(
                    color: style.surfaceTint,
                    radius: DesignRadii.chip,
                    borderColor: style.borderTint,
                  ),
                  child: Icon(style.icon, color: style.foreground, size: 20),
                ),
                const SizedBox(width: DesignSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: DesignSpacing.s8,
                        runSpacing: DesignSpacing.s4,
                        children: [
                          StatusChip(
                            status: style.dormInStatus,
                            label: style.label,
                            compact: true,
                            showDot: false,
                          ),
                          if (room.isAc)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: DesignSpacing.s8,
                                vertical: DesignSpacing.s4,
                              ),
                              decoration: DesignRadii.decoration(
                                color: c.info.background,
                                radius: DesignRadii.chip,
                                borderColor: c.info.border,
                              ),
                              child: Text(
                                'AC',
                                style: t.caption.copyWith(
                                  color: c.info.foreground,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: DesignSpacing.s8),
                      if (tariff > 0)
                        AmountText(
                          amount: tariff,
                          size: AmountTextSize.body,
                          suffix: ' / month',
                        )
                      else
                        Text(
                          'Standard room tariff',
                          style: t.bodyStrong.copyWith(color: c.textPrimary),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Occupant summary for Occupied or Notice beds
          if (bed.status == BedStatus.occupied ||
              bed.status == BedStatus.notice) ...[
            const SizedBox(height: DesignSpacing.s12),
            Container(
              padding: const EdgeInsets.all(DesignSpacing.s12),
              decoration: DesignRadii.decoration(
                color: c.surfaceSecondary,
                radius: DesignRadii.tile,
                borderColor: c.divider,
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: DesignRadii.decoration(
                      color: style.surfaceTint,
                      radius: DesignRadii.chip,
                      borderColor: style.borderTint,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      bed.occupantInitials.isNotEmpty
                          ? bed.occupantInitials
                          : 'TN',
                      style: t.label.copyWith(
                        color: style.foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: DesignSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bed.occupantName?.isNotEmpty == true
                              ? bed.occupantName!
                              : 'Active Tenant',
                          style: t.bodyStrong.copyWith(color: c.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            if (bed.occupantPhone != null) bed.occupantPhone!,
                            if (bed.rentStatus != null)
                              'Rent: ${bed.rentStatus}',
                            if (bed.vacateDate != null)
                              'Vacating: ${bed.vacateDate}',
                          ].join(' · ').ifEmpty('Currently checked in'),
                          style: t.caption.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (bed.notes != null && bed.notes!.isNotEmpty) ...[
            const SizedBox(height: DesignSpacing.s12),
            Text(
              bed.notes!,
              style: t.body.copyWith(color: c.textSecondary),
            ),
          ],

          const SizedBox(height: DesignSpacing.s16),

          // Permission-gated Bed Actions (fail-closed on booking/payment/room perms)
          Consumer(
            builder: (_, ref, _) {
              final perms = ref.watch(permissionsProvider).valueOrNull;
              final canCreateBooking =
                  perms != null &&
                  (perms.isOwner ||
                      perms.hasMenuPermission(
                        'booking',
                        action: PermissionActionType.create,
                      ));
              final canCheckout =
                  perms != null &&
                  (perms.isOwner ||
                      perms.hasMenuPermission(
                        'booking',
                        action: PermissionActionType.edit,
                      ));
              final canCollectRent =
                  perms != null &&
                  (perms.isOwner ||
                      perms.hasMenuPermission(
                        'assets.payments',
                        action: PermissionActionType.create,
                      ));
              final canEditRooms =
                  perms != null &&
                  (perms.isOwner ||
                      perms.hasMenuPermission(
                        'assets.rooms',
                        action: PermissionActionType.edit,
                      ));
              final canDeleteRooms =
                  perms != null &&
                  (perms.isOwner ||
                      perms.hasMenuPermission(
                        'assets.rooms',
                        action: PermissionActionType.delete,
                      ));
              final showEditBed =
                  showManagementActions && canEditRooms && onEditBed != null;
              final showArchive =
                  showManagementActions &&
                  canDeleteRooms &&
                  onArchiveBed != null &&
                  (bed.status == BedStatus.vacant ||
                      bed.status == BedStatus.maintenance);

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (bed.status == BedStatus.vacant) ...[
                    if (canCreateBooking)
                      AppButton(
                        key: const Key('bed_action_check_in'),
                        label: 'Check-In Tenant',
                        leadingIcon: CupertinoIcons.person_badge_plus,
                        expand: true,
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          onCheckIn();
                        },
                      )
                    else if (onViewRoomDetails != null)
                      AppButton(
                        key: const Key('bed_action_view_room_details'),
                        label: 'View Room Details',
                        leadingIcon: CupertinoIcons.house,
                        expand: true,
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          onViewRoomDetails();
                        },
                      ),
                  ] else if (bed.status == BedStatus.occupied ||
                      bed.status == BedStatus.notice) ...[
                    if (canCollectRent && canCheckout) ...[
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              key: const Key('bed_action_collect_rent'),
                              label: 'Collect Rent',
                              leadingIcon: CupertinoIcons.money_dollar_circle,
                              expand: true,
                              onPressed: () {
                                Navigator.of(sheetCtx).pop();
                                onCollectRent();
                              },
                            ),
                          ),
                          const SizedBox(width: DesignSpacing.s12),
                          Expanded(
                            child: AppButton(
                              key: const Key('bed_action_check_out'),
                              label: 'Check-Out',
                              variant: AppButtonVariant.secondary,
                              leadingIcon: CupertinoIcons.arrow_right_square,
                              expand: true,
                              onPressed: () {
                                Navigator.of(sheetCtx).pop();
                                onCheckOut();
                              },
                            ),
                          ),
                        ],
                      ),
                      if (onViewRoomDetails != null)
                        const SizedBox(height: DesignSpacing.s12),
                    ] else if (canCollectRent) ...[
                      AppButton(
                        key: const Key('bed_action_collect_rent'),
                        label: 'Collect Rent',
                        leadingIcon: CupertinoIcons.money_dollar_circle,
                        expand: true,
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          onCollectRent();
                        },
                      ),
                      if (onViewRoomDetails != null)
                        const SizedBox(height: DesignSpacing.s12),
                    ] else if (canCheckout) ...[
                      AppButton(
                        key: const Key('bed_action_check_out'),
                        label: 'Check-Out',
                        variant: AppButtonVariant.secondary,
                        leadingIcon: CupertinoIcons.arrow_right_square,
                        expand: true,
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          onCheckOut();
                        },
                      ),
                      if (onViewRoomDetails != null)
                        const SizedBox(height: DesignSpacing.s12),
                    ],
                    if (onViewRoomDetails != null)
                      AppButton(
                        key: const Key('bed_action_view_details'),
                        label: 'View Details',
                        variant: AppButtonVariant.secondary,
                        leadingIcon: CupertinoIcons.info_circle,
                        expand: true,
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          onViewRoomDetails();
                        },
                      ),
                  ] else if (bed.status == BedStatus.maintenance &&
                      canEditRooms &&
                      onMarkVacant != null) ...[
                    AppButton(
                      key: const Key('bed_action_mark_available'),
                      label: 'Mark Bed Available',
                      leadingIcon: CupertinoIcons.checkmark_circle,
                      expand: true,
                      onPressed: () async {
                        Navigator.of(sheetCtx).pop();
                        await onMarkVacant();
                      },
                    ),
                  ],

                  if (showEditBed || showArchive) ...[
                    const SizedBox(height: DesignSpacing.s12),
                    Row(
                      children: [
                        if (showEditBed)
                          Expanded(
                            child: AppButton(
                              key: const Key('bed_action_edit_bed'),
                              label: 'Edit Bed',
                              variant: AppButtonVariant.secondary,
                              leadingIcon: CupertinoIcons.pencil,
                              expand: true,
                              onPressed: () {
                                Navigator.of(sheetCtx).pop();
                                onEditBed();
                              },
                            ),
                          ),
                        if (showEditBed && showArchive)
                          const SizedBox(width: DesignSpacing.s12),
                        if (showArchive)
                          Expanded(
                            child: AppButton(
                              key: const Key('bed_action_archive_bed'),
                              label: 'Archive Bed',
                              variant: AppButtonVariant.destructive,
                              leadingIcon: CupertinoIcons.archivebox,
                              expand: true,
                              onPressed: () async {
                                Navigator.of(sheetCtx).pop();
                                await onArchiveBed();
                              },
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      );
    },
  );
}

/// Add / Edit Room Bottom Sheet (`BottomSheetScaffold`).
Future<void> showRoomEditorSheet({
  required BuildContext context,
  required int propertyId,
  required RoomMasterLookupsDto lookups,
  RoomItemDto? existingRoom,
  int createdByUserId = 0,
  bool isHostelOrPg = true,
  Set<String> existingRoomNumbers = const <String>{},
  Future<RoomMasterLookupsDto?> Function()? onReloadLookups,
  Future<RoomMasterLookupsDto?> Function(List<String> floorNames)?
  onQuickCreateFloors,
  Future<({int? roomTypeId, RoomMasterLookupsDto? lookups, String? error})>
  Function(String roomTypeName)?
  onQuickCreateRoomType,
  required Future<String?> Function(UpsertRoomPayload payload) onSave,
}) {
  final isEdit = existingRoom != null;
  return showDesignBottomSheet<void>(
    context: context,
    maxHeightFactor: 0.90,
    title: isEdit ? 'Edit Room ${existingRoom.roomNumber}' : 'Add New Room',
    subtitle: isEdit
        ? 'Update room tariff, type, or floor assignment'
        : 'Create a room and assign its floor, category, and tariff',
    bodyBuilder: (_) => _RoomEditorSheetBody(
      propertyId: propertyId,
      lookups: lookups,
      existingRoom: existingRoom,
      createdByUserId: createdByUserId,
      isHostelOrPg: isHostelOrPg,
      existingRoomNumbers: existingRoomNumbers,
      onReloadLookups: onReloadLookups,
      onQuickCreateFloors: onQuickCreateFloors,
      onQuickCreateRoomType: onQuickCreateRoomType,
      onSave: onSave,
    ),
  );
}

class _RoomEditorSheetBody extends StatefulWidget {
  final int propertyId;
  final RoomMasterLookupsDto lookups;
  final RoomItemDto? existingRoom;
  final int createdByUserId;
  final bool isHostelOrPg;
  final Set<String> existingRoomNumbers;
  final Future<RoomMasterLookupsDto?> Function()? onReloadLookups;
  final Future<RoomMasterLookupsDto?> Function(List<String> floorNames)?
  onQuickCreateFloors;
  final Future<({int? roomTypeId, RoomMasterLookupsDto? lookups, String? error})>
  Function(String roomTypeName)?
  onQuickCreateRoomType;
  final Future<String?> Function(UpsertRoomPayload payload) onSave;

  const _RoomEditorSheetBody({
    required this.propertyId,
    required this.lookups,
    this.existingRoom,
    required this.createdByUserId,
    required this.isHostelOrPg,
    required this.existingRoomNumbers,
    this.onReloadLookups,
    this.onQuickCreateFloors,
    this.onQuickCreateRoomType,
    required this.onSave,
  });

  @override
  State<_RoomEditorSheetBody> createState() => _RoomEditorSheetBodyState();
}

class _RoomEditorSheetBodyState extends State<_RoomEditorSheetBody> {
  late final TextEditingController _roomNumCtrl;
  late final TextEditingController _rentCtrl;
  late final TextEditingController _depositCtrl;
  late final TextEditingController _capacityCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _quickRoomTypeCtrl;
  late final TextEditingController _quickFloorCtrl;

  late RoomMasterLookupsDto _currentLookups;
  int? _selectedFloorId;
  int? _selectedRoomTypeId;
  late bool _isAc;
  late bool _isAttachedBathroom;
  bool _isSaving = false;
  bool _isCreatingFloor = false;
  bool _isReloadingFloors = false;
  bool _isCreatingRoomType = false;
  bool _showInlineRoomTypeInput = false;
  String? _formError;

  bool get _isEdit => widget.existingRoom != null;

  int? _resolveInitialFloorId(
    RoomItemDto? existingRoom,
    List<FloorDto> floors,
  ) {
    if (existingRoom?.floorId != null && existingRoom!.floorId! > 0) {
      return existingRoom.floorId;
    }
    if (existingRoom != null && existingRoom.floorName.trim().isNotEmpty) {
      final needle = existingRoom.floorName.trim().toLowerCase();
      for (final f in floors) {
        if (f.floorName.trim().toLowerCase() == needle && f.floorId > 0) {
          return f.floorId;
        }
      }
    }
    return floors.isNotEmpty ? floors.first.floorId : null;
  }

  int? _resolveInitialRoomTypeId(
    RoomItemDto? existingRoom,
    List<RoomTypeDto> roomTypes,
  ) {
    if (existingRoom?.roomTypeId != null && existingRoom!.roomTypeId! > 0) {
      return existingRoom.roomTypeId;
    }
    if (existingRoom != null && existingRoom.roomTypeName.trim().isNotEmpty) {
      final needle = existingRoom.roomTypeName.trim().toLowerCase();
      for (final rt in roomTypes) {
        if (rt.roomTypeName.trim().toLowerCase() == needle &&
            rt.roomTypeId > 0) {
          return rt.roomTypeId;
        }
      }
    }
    return roomTypes.isNotEmpty ? roomTypes.first.roomTypeId : null;
  }

  @override
  void initState() {
    super.initState();
    final existingRoom = widget.existingRoom;
    _roomNumCtrl = TextEditingController(text: existingRoom?.roomNumber ?? '');
    _rentCtrl = TextEditingController(
      text: (existingRoom?.monthlyRent ?? 0) > 0
          ? existingRoom!.monthlyRent.toStringAsFixed(0)
          : '',
    );
    _depositCtrl = TextEditingController(
      text: (existingRoom?.securityDeposit ?? 0) > 0
          ? existingRoom!.securityDeposit.toStringAsFixed(0)
          : '',
    );
    _capacityCtrl = TextEditingController(
      text: '${existingRoom?.capacity ?? 2}',
    );
    _descCtrl = TextEditingController(text: existingRoom?.description ?? '');
    _quickRoomTypeCtrl = TextEditingController();
    _quickFloorCtrl = TextEditingController(text: 'Ground Floor');

    _currentLookups = widget.lookups;
    _selectedFloorId = _resolveInitialFloorId(
      existingRoom,
      _currentLookups.floors,
    );
    _selectedRoomTypeId = _resolveInitialRoomTypeId(
      existingRoom,
      _currentLookups.roomTypes,
    );
    _isAc = existingRoom?.isAc ?? false;
    _isAttachedBathroom = existingRoom?.isAttachedBathroom ?? false;
  }

  @override
  void dispose() {
    _roomNumCtrl.dispose();
    _rentCtrl.dispose();
    _depositCtrl.dispose();
    _capacityCtrl.dispose();
    _descCtrl.dispose();
    _quickRoomTypeCtrl.dispose();
    _quickFloorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: _roomNumCtrl,
          label: 'Room Number',
          hintText: 'e.g. 101, 204-A',
          prefixIcon: CupertinoIcons.number,
          maxLength: FormValidators.maxShortTextLength,
        ),
        const SizedBox(height: DesignSpacing.s12),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                controller: _rentCtrl,
                label: 'Monthly Tariff (₹)',
                hintText: '8500',
                prefixIcon: CupertinoIcons.money_dollar,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ),
            const SizedBox(width: DesignSpacing.s12),
            Expanded(
              child: AppTextField(
                controller: _capacityCtrl,
                label: 'Occupancy / Beds',
                hintText: '2',
                prefixIcon: CupertinoIcons.bed_double,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: DesignSpacing.s12),
        AppTextField(
          controller: _depositCtrl,
          label: 'Security Deposit (₹, Optional)',
          hintText: 'e.g. 2000',
          prefixIcon: CupertinoIcons.shield,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        if (!_isEdit && widget.isHostelOrPg) ...[
          const SizedBox(height: DesignSpacing.s8),
          Row(
            children: [
              Icon(
                CupertinoIcons.info_circle,
                size: 15,
                color: c.info.foreground,
              ),
              const SizedBox(width: DesignSpacing.s8),
              Expanded(
                child: Text(
                  'Beds (B1–B${int.tryParse(_capacityCtrl.text.trim()) ?? 2}) are auto-created on the server based on occupancy.',
                  style: t.caption.copyWith(color: c.textSecondary),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: DesignSpacing.s16),

        // AC & Attached Bathroom Toggles
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignSpacing.s12,
            vertical: DesignSpacing.s8,
          ),
          decoration: DesignRadii.decoration(
            color: c.surfaceSecondary,
            radius: DesignRadii.tile,
            borderColor: c.divider,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    CupertinoIcons.snow,
                    size: 18,
                    color: c.info.foreground,
                  ),
                  const SizedBox(width: DesignSpacing.s12),
                  Expanded(
                    child: Text(
                      'Air Conditioned (AC) Room',
                      style: t.bodyStrong.copyWith(color: c.textPrimary),
                    ),
                  ),
                  CupertinoSwitch(
                    value: _isAc,
                    activeTrackColor: c.brandPrimary,
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      setState(() => _isAc = v);
                    },
                  ),
                ],
              ),
              Divider(height: DesignSpacing.s12, color: c.divider),
              Row(
                children: [
                  Icon(
                    CupertinoIcons.drop,
                    size: 18,
                    color: c.success.foreground,
                  ),
                  const SizedBox(width: DesignSpacing.s12),
                  Expanded(
                    child: Text(
                      'Attached Bathroom',
                      style: t.bodyStrong.copyWith(color: c.textPrimary),
                    ),
                  ),
                  CupertinoSwitch(
                    value: _isAttachedBathroom,
                    activeTrackColor: c.brandPrimary,
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      setState(() => _isAttachedBathroom = v);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),

        // Floor Selection (Required by App_ListRooms INNER JOIN Floors)
        const SizedBox(height: DesignSpacing.s16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Floor *',
              style: t.labelCompact.copyWith(color: c.textSecondary),
            ),
            if (widget.onReloadLookups != null)
              AppButton(
                label: 'Refresh Floors',
                variant: AppButtonVariant.text,
                size: AppButtonSize.compact,
                leadingIcon: CupertinoIcons.refresh,
                isLoading: _isReloadingFloors,
                onPressed: _isReloadingFloors
                    ? null
                    : () async {
                        setState(() {
                          _isReloadingFloors = true;
                          _formError = null;
                        });
                        final fresh = await widget.onReloadLookups!();
                        if (!mounted) return;
                        setState(() {
                          _isReloadingFloors = false;
                          if (fresh != null) {
                            _currentLookups = fresh;
                            if ((_selectedFloorId == null ||
                                    _selectedFloorId! <= 0) &&
                                fresh.floors.isNotEmpty) {
                              _selectedFloorId = _resolveInitialFloorId(
                                widget.existingRoom,
                                fresh.floors,
                              );
                            }
                            if ((_selectedRoomTypeId == null ||
                                    _selectedRoomTypeId! <= 0) &&
                                fresh.roomTypes.isNotEmpty) {
                              _selectedRoomTypeId = _resolveInitialRoomTypeId(
                                widget.existingRoom,
                                fresh.roomTypes,
                              );
                            }
                          }
                        });
                      },
              ),
          ],
        ),
        const SizedBox(height: DesignSpacing.s8),
        if (_currentLookups.floors.isNotEmpty)
          Wrap(
            spacing: DesignSpacing.s8,
            runSpacing: DesignSpacing.s8,
            children: _currentLookups.floors.map((f) {
              final active = _selectedFloorId == f.floorId;
              return _SelectorPill(
                label: f.floorName,
                selected: active,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _selectedFloorId = f.floorId;
                    _formError = null;
                  });
                },
              );
            }).toList(),
          )
        else
          Container(
            padding: const EdgeInsets.all(DesignSpacing.s12),
            decoration: DesignRadii.decoration(
              color: c.warning.background,
              radius: DesignRadii.tile,
              borderColor: c.warning.border,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'No floors configured for this property yet. Add at least one floor first.',
                  style: t.labelCompact.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: DesignSpacing.s8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _quickFloorCtrl,
                        hintText: 'e.g. Ground Floor',
                        semanticsLabel: 'New floor name',
                      ),
                    ),
                    const SizedBox(width: DesignSpacing.s8),
                    AppButton(
                      label: 'Save Floor',
                      size: AppButtonSize.compact,
                      isLoading: _isCreatingFloor,
                      onPressed:
                          (_isCreatingFloor ||
                              widget.onQuickCreateFloors == null)
                          ? null
                          : () async {
                              final name = _quickFloorCtrl.text.trim();
                              if (name.isEmpty) return;
                              setState(() {
                                _isCreatingFloor = true;
                                _formError = null;
                              });
                              final updated = await widget.onQuickCreateFloors!(
                                <String>[
                                  name,
                                  if (name.toLowerCase() == 'ground floor')
                                    '1st Floor',
                                ],
                              );
                              if (!mounted) return;
                              setState(() {
                                _isCreatingFloor = false;
                                if (updated != null &&
                                    updated.floors.isNotEmpty) {
                                  _currentLookups = updated;
                                  _selectedFloorId =
                                      updated.floors.first.floorId;
                                } else {
                                  _formError =
                                      'Could not save floor. Please try again.';
                                }
                              });
                            },
                    ),
                  ],
                ),
              ],
            ),
          ),

        // Room Type Selection (Required by App_ListRooms INNER JOIN RoomTypes)
        const SizedBox(height: DesignSpacing.s16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Room Type *',
              style: t.labelCompact.copyWith(color: c.textSecondary),
            ),
            if (widget.onQuickCreateRoomType != null)
              AppButton(
                label: _showInlineRoomTypeInput ? 'Cancel' : '+ Add Type',
                variant: AppButtonVariant.text,
                size: AppButtonSize.compact,
                onPressed: () => setState(
                  () => _showInlineRoomTypeInput = !_showInlineRoomTypeInput,
                ),
              ),
          ],
        ),
        const SizedBox(height: DesignSpacing.s4),
        if (_currentLookups.roomTypes.isNotEmpty)
          Wrap(
            spacing: DesignSpacing.s8,
            runSpacing: DesignSpacing.s8,
            children: _currentLookups.roomTypes.map((rt) {
              final active = _selectedRoomTypeId == rt.roomTypeId;
              return _SelectorPill(
                label: rt.roomTypeName,
                selected: active,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _selectedRoomTypeId = rt.roomTypeId;
                    _formError = null;
                    if (!_isEdit) {
                      if (rt.capacity > 0) {
                        _capacityCtrl.text = '${rt.capacity}';
                      }
                      if (rt.defaultRent > 0 && _rentCtrl.text.isEmpty) {
                        _rentCtrl.text = rt.defaultRent.toStringAsFixed(0);
                      }
                      _isAc = rt.isAc;
                    }
                  });
                },
              );
            }).toList(),
          ),

        if (_showInlineRoomTypeInput || _currentLookups.roomTypes.isEmpty) ...[
          const SizedBox(height: DesignSpacing.s8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: AppTextField(
                  controller: _quickRoomTypeCtrl,
                  hintText: 'New type (e.g. 2-Sharing, Deluxe)',
                  semanticsLabel: 'New room type name',
                ),
              ),
              const SizedBox(width: DesignSpacing.s8),
              AppButton(
                label: 'Add Type',
                size: AppButtonSize.compact,
                isLoading: _isCreatingRoomType,
                onPressed:
                    (_isCreatingRoomType ||
                        widget.onQuickCreateRoomType == null)
                    ? null
                    : () async {
                        final typeName = _quickRoomTypeCtrl.text.trim();
                        if (typeName.isEmpty) return;
                        setState(() {
                          _isCreatingRoomType = true;
                          _formError = null;
                        });
                        final res = await widget.onQuickCreateRoomType!(
                          typeName,
                        );
                        if (!mounted) return;
                        setState(() {
                          _isCreatingRoomType = false;
                          if (res.error != null) {
                            _formError = res.error;
                          } else if (res.lookups != null) {
                            _currentLookups = res.lookups!;
                            _selectedRoomTypeId =
                                res.roomTypeId ??
                                (_currentLookups.roomTypes.isNotEmpty
                                    ? _currentLookups
                                          .roomTypes
                                          .first
                                          .roomTypeId
                                    : null);
                            _quickRoomTypeCtrl.clear();
                            _showInlineRoomTypeInput = false;
                          }
                        });
                      },
              ),
            ],
          ),
        ],

        const SizedBox(height: DesignSpacing.s16),
        AppTextField(
          controller: _descCtrl,
          label: 'Notes (Optional)',
          hintText: 'Corner balcony, attached washroom...',
          maxLines: 2,
          maxLength: FormValidators.maxNotesLength,
        ),

        if (_formError != null) ...[
          const SizedBox(height: DesignSpacing.s12),
          Container(
            padding: const EdgeInsets.all(DesignSpacing.s12),
            decoration: DesignRadii.decoration(
              color: c.danger.background,
              radius: DesignRadii.chip,
              borderColor: c.danger.border,
            ),
            child: Text(
              _formError!,
              style: t.labelCompact.copyWith(color: c.danger.foreground),
            ),
          ),
        ],

        const SizedBox(height: DesignSpacing.s16),
        AppButton(
          label: _isEdit ? 'Save Room Changes' : 'Create Room',
          isLoading: _isSaving,
          expand: true,
          leadingIcon: _isEdit
              ? CupertinoIcons.checkmark_alt
              : CupertinoIcons.plus,
          onPressed: _isSaving
              ? null
              : () async {
                  final roomNumber = _roomNumCtrl.text.trim();
                  if (roomNumber.isEmpty) {
                    setState(() => _formError = 'Please enter a room number.');
                    return;
                  }
                  if (!_isEdit &&
                      widget.existingRoomNumbers.contains(
                        roomNumber.toLowerCase(),
                      )) {
                    setState(
                      () => _formError =
                          'Room "$roomNumber" already exists in this property.',
                    );
                    return;
                  }
                  if (_selectedFloorId == null || _selectedFloorId! <= 0) {
                    setState(
                      () => _formError =
                          'Please select or create a floor before saving this room.',
                    );
                    return;
                  }
                  if (_selectedRoomTypeId == null ||
                      _selectedRoomTypeId! <= 0) {
                    setState(
                      () => _formError =
                          'Please select or create a room type before saving this room.',
                    );
                    return;
                  }
                  final capacityError = FormValidators.integerInRange(
                    _capacityCtrl.text,
                    label: 'Occupancy / bed capacity',
                    min: 1,
                    max: FormValidators.maxRoomCapacity,
                  );
                  if (capacityError != null) {
                    setState(() => _formError = capacityError);
                    return;
                  }
                  final capacity = int.parse(_capacityCtrl.text.trim());

                  final moneyError = FormValidators.firstError([
                    () => FormValidators.money(
                      _rentCtrl.text,
                      label: 'Monthly rent',
                      required: false,
                    ),
                    () => FormValidators.money(
                      _depositCtrl.text,
                      label: 'Security deposit',
                      required: false,
                    ),
                    () => FormValidators.maxLength(
                      roomNumber,
                      FormValidators.maxShortTextLength,
                      label: 'Room number',
                    ),
                    () => FormValidators.maxLength(
                      _descCtrl.text,
                      FormValidators.maxNotesLength,
                      label: 'Notes',
                    ),
                  ]);
                  if (moneyError != null) {
                    setState(() => _formError = moneyError);
                    return;
                  }

                  final rent = FormValidators.parseMoney(_rentCtrl.text) ?? 0.0;
                  final deposit =
                      FormValidators.parseMoney(_depositCtrl.text) ?? 0.0;

                  setState(() {
                    _isSaving = true;
                    _formError = null;
                  });
                  final err = await widget.onSave(
                    UpsertRoomPayload(
                      roomId: widget.existingRoom?.roomId,
                      propertyId: widget.propertyId,
                      roomNumber: roomNumber,
                      floorId: _selectedFloorId,
                      roomTypeId: _selectedRoomTypeId,
                      isAc: _isAc,
                      isAttachedBathroom: _isAttachedBathroom,
                      isAvailable: true,
                      monthlyRent: rent,
                      securityDeposit: deposit,
                      capacity: capacity,
                      description: _descCtrl.text.trim(),
                      createdBy: widget.createdByUserId,
                      monthlyFeeTypeId: _currentLookups.monthlyFeeTypeId,
                    ),
                  );
                  if (!mounted) return;
                  if (err == null) {
                    if (context.mounted) Navigator.of(context).pop();
                  } else {
                    setState(() {
                      _isSaving = false;
                      _formError = err;
                    });
                  }
                },
        ),
      ],
    );
  }
}

/// Add / Edit Bed Bottom Sheet (`BottomSheetScaffold`).
Future<void> showBedEditorSheet({
  required BuildContext context,
  required int propertyId,
  required RoomItemDto room,
  required RoomMasterLookupsDto lookups,
  BedItemDto? existingBed,
  required Future<String?> Function(UpsertBedPayload payload) onSave,
}) {
  final isEdit = existingBed != null;
  return showDesignBottomSheet<void>(
    context: context,
    title: isEdit
        ? 'Edit Bed ${existingBed.bedNumber}'
        : 'Add Bed to Room ${room.roomNumber}',
    subtitle: '${room.floorName} · ${room.roomTypeName}',
    bodyBuilder: (_) => _BedEditorSheetBody(
      propertyId: propertyId,
      room: room,
      lookups: lookups,
      existingBed: existingBed,
      onSave: onSave,
    ),
  );
}

class _BedEditorSheetBody extends StatefulWidget {
  final int propertyId;
  final RoomItemDto room;
  final RoomMasterLookupsDto lookups;
  final BedItemDto? existingBed;
  final Future<String?> Function(UpsertBedPayload payload) onSave;

  const _BedEditorSheetBody({
    required this.propertyId,
    required this.room,
    required this.lookups,
    this.existingBed,
    required this.onSave,
  });

  @override
  State<_BedEditorSheetBody> createState() => _BedEditorSheetBodyState();
}

class _BedEditorSheetBodyState extends State<_BedEditorSheetBody> {
  late final TextEditingController _bedNumCtrl;
  late final TextEditingController _rentCtrl;
  late final TextEditingController _notesCtrl;

  int? _selectedBedTypeId;
  late BedStatus _selectedStatus;
  bool _isSaving = false;
  String? _formError;

  bool get _isEdit => widget.existingBed != null;

  @override
  void initState() {
    super.initState();
    final existingBed = widget.existingBed;
    final room = widget.room;
    _bedNumCtrl = TextEditingController(
      text:
          existingBed?.bedNumber ??
          '${room.roomNumber}-${bedIndexToAlphaLabel(room.beds.length)}',
    );
    final initialRent = (existingBed?.monthlyRent ?? 0) > 0
        ? existingBed!.monthlyRent
        : room.monthlyRent;
    _rentCtrl = TextEditingController(
      text: initialRent > 0 ? initialRent.toStringAsFixed(0) : '',
    );
    _notesCtrl = TextEditingController(text: existingBed?.notes ?? '');
    _selectedBedTypeId =
        existingBed?.bedTypeId ??
        (widget.lookups.bedTypes.isNotEmpty
            ? widget.lookups.bedTypes.first.bedTypeId
            : null);
    _selectedStatus = existingBed?.status ?? BedStatus.vacant;
  }

  @override
  void dispose() {
    _bedNumCtrl.dispose();
    _rentCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: _bedNumCtrl,
          label: 'Bed Code / Label',
          hintText: 'e.g. 101-A, Upper-1',
          prefixIcon: CupertinoIcons.bed_double,
          maxLength: FormValidators.maxShortTextLength,
        ),
        const SizedBox(height: DesignSpacing.s12),
        AppTextField(
          controller: _rentCtrl,
          label: 'Monthly Tariff (₹)',
          hintText: '8500',
          prefixIcon: CupertinoIcons.money_dollar,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),

        if (widget.lookups.bedTypes.isNotEmpty) ...[
          const SizedBox(height: DesignSpacing.s16),
          Text(
            'Bed Type',
            style: t.labelCompact.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: DesignSpacing.s8),
          Wrap(
            spacing: DesignSpacing.s8,
            runSpacing: DesignSpacing.s8,
            children: widget.lookups.bedTypes.map((bt) {
              return _SelectorPill(
                label: bt.bedTypeName,
                selected: _selectedBedTypeId == bt.bedTypeId,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedBedTypeId = bt.bedTypeId);
                },
              );
            }).toList(),
          ),
        ],

        const SizedBox(height: DesignSpacing.s16),
        Text(
          'Bed Status',
          style: t.labelCompact.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: DesignSpacing.s8),
        Wrap(
          spacing: DesignSpacing.s8,
          runSpacing: DesignSpacing.s8,
          children: BedStatus.values.map((st) {
            final style = BedStatusStyle.fromTokens(st, c);
            return _SelectorPill(
              label: st.label,
              selected: _selectedStatus == st,
              statusToken: c.status(style.dormInStatus),
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedStatus = st);
              },
            );
          }).toList(),
        ),

        const SizedBox(height: DesignSpacing.s16),
        AppTextField(
          controller: _notesCtrl,
          label: 'Notes (Optional)',
          hintText: 'Near window, new orthopedic mattress...',
          maxLines: 2,
          maxLength: FormValidators.maxNotesLength,
        ),

        if (_formError != null) ...[
          const SizedBox(height: DesignSpacing.s12),
          Container(
            padding: const EdgeInsets.all(DesignSpacing.s12),
            decoration: DesignRadii.decoration(
              color: c.danger.background,
              radius: DesignRadii.chip,
              borderColor: c.danger.border,
            ),
            child: Text(
              _formError!,
              style: t.labelCompact.copyWith(color: c.danger.foreground),
            ),
          ),
        ],

        const SizedBox(height: DesignSpacing.s16),
        AppButton(
          label: _isEdit ? 'Save Bed Changes' : 'Add Bed',
          isLoading: _isSaving,
          expand: true,
          leadingIcon: _isEdit
              ? CupertinoIcons.checkmark_alt
              : CupertinoIcons.plus,
          onPressed: _isSaving
              ? null
              : () async {
                  final bedNumber = _bedNumCtrl.text.trim();
                  if (bedNumber.isEmpty) {
                    setState(() => _formError = 'Please enter a bed code.');
                    return;
                  }
                  final bedError = FormValidators.firstError([
                    () => FormValidators.money(
                      _rentCtrl.text,
                      label: 'Bed rent',
                      required: false,
                    ),
                    () => FormValidators.maxLength(
                      bedNumber,
                      FormValidators.maxShortTextLength,
                      label: 'Bed code',
                    ),
                    () => FormValidators.maxLength(
                      _notesCtrl.text,
                      FormValidators.maxNotesLength,
                      label: 'Notes',
                    ),
                  ]);
                  if (bedError != null) {
                    setState(() => _formError = bedError);
                    return;
                  }
                  final rent = FormValidators.parseMoney(_rentCtrl.text) ?? 0.0;
                  setState(() {
                    _isSaving = true;
                    _formError = null;
                  });
                  final err = await widget.onSave(
                    UpsertBedPayload(
                      bedId: widget.existingBed?.bedId,
                      propertyId: widget.propertyId,
                      roomId: widget.room.roomId,
                      bedNumber: bedNumber,
                      bedTypeId: _selectedBedTypeId,
                      monthlyRent: rent,
                      status: _selectedStatus,
                      notes: _notesCtrl.text.trim(),
                    ),
                  );
                  if (!mounted) return;
                  if (err == null) {
                    if (context.mounted) Navigator.of(context).pop();
                  } else {
                    setState(() {
                      _isSaving = false;
                      _formError = err;
                    });
                  }
                },
        ),
      ],
    );
  }
}

class _SelectorPill extends StatelessWidget {
  final String label;
  final bool selected;
  final DesignStatusToken? statusToken;
  final VoidCallback onTap;

  const _SelectorPill({
    required this.label,
    required this.selected,
    this.statusToken,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    final bg = selected
        ? (statusToken?.background ?? c.brandContainer)
        : c.surfaceSecondary;
    final border = selected
        ? (statusToken?.border ?? c.brandPrimary)
        : c.border;
    final fg = selected
        ? (statusToken?.foreground ?? c.brandText)
        : c.textPrimary;
    final shape = DesignRadii.chipShape(
      side: BorderSide(color: border, width: selected ? 1.3 : 1),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: DecoratedBox(
        decoration: ShapeDecoration(color: bg, shape: shape),
        child: Material(
          type: MaterialType.transparency,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: shape,
            hoverColor: c.interactiveHover,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: DesignSpacing.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignSpacing.s12,
                  vertical: DesignSpacing.s8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (statusToken != null) ...[
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: statusToken!.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: DesignSpacing.s8),
                    ],
                    Text(
                      label,
                      style: t.labelCompact.copyWith(
                        color: fg,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension _StringIfEmptyX on String {
  String ifEmpty(String fallback) => trim().isEmpty ? fallback : this;
}
