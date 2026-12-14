import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../../core/validation/domain/form_validators.dart';
import '../../infrastructure/dtos/room_bed_dtos.dart';
import 'bed_status_style.dart';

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
        padding: const EdgeInsets.only(top: 6),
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

/// 1-Tap Bed Action G2 Bottom Sheet.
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
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final style = BedStatusStyle.of(bed.status, isDark: isDark);
  final primaryText = isDark
      ? AppColors.darkTextPrimary
      : AppColors.lightTextPrimary;
  final secondaryText = isDark
      ? AppColors.darkTextSecondary
      : AppColors.lightTextSecondary;
  final elevated = isDark
      ? AppColors.darkElevatedSurface
      : AppColors.lightBackground;

  final tariff = bed.monthlyRent > 0 ? bed.monthlyRent : room.monthlyRent;

  return showIosG2BottomSheet<void>(
    context: context,
    title: 'Bed ${bed.bedNumber} · Room ${room.roomNumber}',
    subtitle: '${room.floorName} · ${bed.bedTypeName}',
    builder: (sheetCtx) {
      return SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status & Tariff summary card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: AppShapes.decoration(
                color: elevated,
                radius: AppShapes.tileRadius,
                borderColor: style.borderTint,
                borderWidth: 1,
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: AppShapes.decoration(
                      color: style.surfaceTint,
                      radius: 12,
                    ),
                    child: Icon(style.icon, color: style.accent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: AppShapes.decoration(
                                color: style.surfaceTint,
                                radius: 8,
                              ),
                              child: Text(
                                style.label,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: style.accent,
                                ),
                              ),
                            ),
                            if (room.isAc) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: AppShapes.decoration(
                                  color: AppColors.appleBlue.withValues(
                                    alpha: isDark ? 0.22 : 0.12,
                                  ),
                                  radius: 8,
                                ),
                                child: const Text(
                                  'AC',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.appleBlue,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tariff > 0
                              ? '${formatInr(tariff)} / month'
                              : 'Standard room tariff',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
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
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppShapes.decoration(
                  color: elevated,
                  radius: AppShapes.tileRadius,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: AppShapes.decoration(
                        color: AppColors.brandRose.withValues(
                          alpha: isDark ? 0.22 : 0.12,
                        ),
                        radius: 12,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        bed.occupantInitials.isNotEmpty
                            ? bed.occupantInitials
                            : 'TN',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandRose,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bed.occupantName?.isNotEmpty == true
                                ? bed.occupantName!
                                : 'Active Tenant',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: primaryText,
                            ),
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
                            style: TextStyle(
                              fontSize: 12.5,
                              color: secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (bed.notes != null && bed.notes!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                bed.notes!,
                style: TextStyle(fontSize: 13, color: secondaryText),
              ),
            ],

            const SizedBox(height: 18),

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
                        IosG2Button(
                          key: const Key('bed_action_check_in'),
                          label: 'Check-In Tenant',
                          leadingIcon: CupertinoIcons.person_badge_plus,
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            onCheckIn();
                          },
                        )
                      else if (onViewRoomDetails != null)
                        IosG2Button(
                          key: const Key('bed_action_view_room_details'),
                          label: 'View Room Details',
                          leadingIcon: CupertinoIcons.house,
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
                              child: IosG2Button(
                                key: const Key('bed_action_collect_rent'),
                                label: 'Collect Rent',
                                leadingIcon:
                                    CupertinoIcons.money_dollar_circle,
                                onPressed: () {
                                  Navigator.of(sheetCtx).pop();
                                  onCollectRent();
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: IosG2Button(
                                key: const Key('bed_action_check_out'),
                                label: 'Check-Out',
                                variant: IosG2ButtonVariant.secondary,
                                leadingIcon: CupertinoIcons.arrow_right_square,
                                onPressed: () {
                                  Navigator.of(sheetCtx).pop();
                                  onCheckOut();
                                },
                              ),
                            ),
                          ],
                        ),
                        if (onViewRoomDetails != null)
                          const SizedBox(height: 10),
                      ] else if (canCollectRent) ...[
                        IosG2Button(
                          key: const Key('bed_action_collect_rent'),
                          label: 'Collect Rent',
                          leadingIcon: CupertinoIcons.money_dollar_circle,
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            onCollectRent();
                          },
                        ),
                        if (onViewRoomDetails != null)
                          const SizedBox(height: 10),
                      ] else if (canCheckout) ...[
                        IosG2Button(
                          key: const Key('bed_action_check_out'),
                          label: 'Check-Out',
                          variant: IosG2ButtonVariant.secondary,
                          leadingIcon: CupertinoIcons.arrow_right_square,
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            onCheckOut();
                          },
                        ),
                        if (onViewRoomDetails != null)
                          const SizedBox(height: 10),
                      ],
                      if (onViewRoomDetails != null)
                        IosG2Button(
                          key: const Key('bed_action_view_details'),
                          label: 'View Details',
                          variant: IosG2ButtonVariant.secondary,
                          leadingIcon: CupertinoIcons.info_circle,
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            onViewRoomDetails();
                          },
                        ),
                    ] else if (bed.status == BedStatus.maintenance &&
                        canEditRooms &&
                        onMarkVacant != null) ...[
                      IosG2Button(
                        key: const Key('bed_action_mark_available'),
                        label: 'Mark Bed Available',
                        leadingIcon: CupertinoIcons.checkmark_circle,
                        onPressed: () async {
                          Navigator.of(sheetCtx).pop();
                          await onMarkVacant();
                        },
                      ),
                    ],

                    if (showEditBed || showArchive) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (showEditBed)
                            Expanded(
                              child: IosG2Button(
                                key: const Key('bed_action_edit_bed'),
                                label: 'Edit Bed',
                                variant: IosG2ButtonVariant.secondary,
                                height: 46,
                                leadingIcon: CupertinoIcons.pencil,
                                onPressed: () {
                                  Navigator.of(sheetCtx).pop();
                                  onEditBed();
                                },
                              ),
                            ),
                          if (showEditBed && showArchive)
                            const SizedBox(width: 10),
                          if (showArchive)
                            Expanded(
                              child: IosG2Button(
                                key: const Key('bed_action_archive_bed'),
                                label: 'Archive Bed',
                                variant: IosG2ButtonVariant.destructive,
                                height: 46,
                                leadingIcon: CupertinoIcons.archivebox,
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
        ),
      );
    },
  );
}

/// Add / Edit Room G2 Bottom Sheet.
Future<void> showRoomEditorSheet({
  required BuildContext context,
  required int propertyId,
  required RoomMasterLookupsDto lookups,
  RoomItemDto? existingRoom,
  int createdByUserId = 0,
  bool isHostelOrPg = true,
  Set<String> existingRoomNumbers = const <String>{},
  Future<RoomMasterLookupsDto?> Function(List<String> floorNames)?
  onQuickCreateFloors,
  Future<({int? roomTypeId, RoomMasterLookupsDto? lookups, String? error})>
  Function(String roomTypeName)?
  onQuickCreateRoomType,
  required Future<String?> Function(UpsertRoomPayload payload) onSave,
}) {
  final isEdit = existingRoom != null;
  return showIosG2BottomSheet<void>(
    context: context,
    heightFactor: 0.90,
    title: isEdit ? 'Edit Room ${existingRoom.roomNumber}' : 'Add New Room',
    subtitle: isEdit
        ? 'Update room tariff, type, or floor assignment'
        : 'Create a room and assign its floor, category, and tariff',
    builder: (_) => _RoomEditorSheetBody(
      propertyId: propertyId,
      lookups: lookups,
      existingRoom: existingRoom,
      createdByUserId: createdByUserId,
      isHostelOrPg: isHostelOrPg,
      existingRoomNumbers: existingRoomNumbers,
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
  bool _isCreatingRoomType = false;
  bool _showInlineRoomTypeInput = false;
  String? _formError;

  bool get _isEdit => widget.existingRoom != null;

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
    _selectedFloorId =
        existingRoom?.floorId ??
        (_currentLookups.floors.isNotEmpty
            ? _currentLookups.floors.first.floorId
            : null);
    _selectedRoomTypeId =
        existingRoom?.roomTypeId ??
        (_currentLookups.roomTypes.isNotEmpty
            ? _currentLookups.roomTypes.first.roomTypeId
            : null);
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final elevatedBg = isDark
        ? AppColors.darkElevatedSurface
        : AppColors.lightBackground;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IosG2TextField(
            controller: _roomNumCtrl,
            label: 'Room Number',
            hintText: 'e.g. 101, 204-A',
            prefixIcon: CupertinoIcons.number,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: IosG2TextField(
                  controller: _rentCtrl,
                  label: 'Monthly Tariff (₹)',
                  hintText: '8500',
                  prefixIcon: CupertinoIcons.money_dollar,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: IosG2TextField(
                  controller: _capacityCtrl,
                  label: 'Occupancy / Beds',
                  hintText: '2',
                  prefixIcon: CupertinoIcons.bed_double,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          IosG2TextField(
            controller: _depositCtrl,
            label: 'Security Deposit (₹, Optional)',
            hintText: 'e.g. 2000',
            prefixIcon: CupertinoIcons.shield,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),
          if (!_isEdit && widget.isHostelOrPg) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  CupertinoIcons.info_circle,
                  size: 14,
                  color: AppColors.appleBlue,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Beds (B1–B${int.tryParse(_capacityCtrl.text.trim()) ?? 2}) are auto-created on the server based on occupancy.',
                    style: TextStyle(fontSize: 12, color: secondaryText),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),

          // AC & Attached Bathroom Toggles
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            decoration: AppShapes.decoration(
              color: elevatedBg,
              radius: AppShapes.tileRadius,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      CupertinoIcons.snow,
                      size: 18,
                      color: AppColors.appleBlue,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Air Conditioned (AC) Room',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: primaryText,
                        ),
                      ),
                    ),
                    CupertinoSwitch(
                      value: _isAc,
                      activeTrackColor: AppColors.brandRose,
                      onChanged: (v) {
                        HapticFeedback.selectionClick();
                        setState(() => _isAc = v);
                      },
                    ),
                  ],
                ),
                Divider(
                  height: 14,
                  color: isDark ? AppColors.darkSeparator : AppColors.lightBorder,
                ),
                Row(
                  children: [
                    const Icon(
                      CupertinoIcons.drop,
                      size: 18,
                      color: AppColors.appleGreen,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Attached Bathroom',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: primaryText,
                        ),
                      ),
                    ),
                    CupertinoSwitch(
                      value: _isAttachedBathroom,
                      activeTrackColor: AppColors.brandRose,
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
          const SizedBox(height: 14),
          Text(
            'Floor *',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: secondaryText,
            ),
          ),
          const SizedBox(height: 8),
          if (_currentLookups.floors.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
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
              padding: const EdgeInsets.all(12),
              decoration: AppShapes.decoration(
                color: AppColors.appleOrange.withValues(
                  alpha: isDark ? 0.16 : 0.08,
                ),
                radius: 14,
                borderColor: AppColors.appleOrange.withValues(alpha: 0.35),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'No floors configured for this property yet. Add at least one floor first.',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: CupertinoTextField(
                          controller: _quickFloorCtrl,
                          placeholder: 'e.g. Ground Floor',
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 9,
                          ),
                          style: TextStyle(
                            fontSize: 13.5,
                            color: primaryText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CupertinoButton.filled(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: const Size(0, 36),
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
                                final updated = await widget
                                    .onQuickCreateFloors!(<String>[
                                  name,
                                  if (name.toLowerCase() == 'ground floor')
                                    '1st Floor',
                                ]);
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
                        child: _isCreatingFloor
                            ? const CupertinoActivityIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Save Floor',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // Room Type Selection (Required by App_ListRooms INNER JOIN RoomTypes)
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Room Type *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: secondaryText,
                ),
              ),
              if (widget.onQuickCreateRoomType != null)
                GestureDetector(
                  onTap: () => setState(
                    () => _showInlineRoomTypeInput = !_showInlineRoomTypeInput,
                  ),
                  child: Text(
                    _showInlineRoomTypeInput ? 'Cancel' : '+ Add Type',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandRose,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_currentLookups.roomTypes.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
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

          if (_showInlineRoomTypeInput ||
              _currentLookups.roomTypes.isEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: CupertinoTextField(
                    controller: _quickRoomTypeCtrl,
                    placeholder: 'New type (e.g. 2-Sharing, Deluxe)',
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    style: TextStyle(fontSize: 13.5, color: primaryText),
                  ),
                ),
                const SizedBox(width: 8),
                CupertinoButton.filled(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  minimumSize: const Size(0, 36),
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
                  child: _isCreatingRoomType
                      ? const CupertinoActivityIndicator(color: Colors.white)
                      : const Text(
                          'Add Type',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 14),
          IosG2TextField(
            controller: _descCtrl,
            label: 'Notes (Optional)',
            hintText: 'Corner balcony, attached washroom...',
            maxLines: 2,
          ),

          if (_formError != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: AppShapes.decoration(
                color: AppColors.appleRed.withValues(
                  alpha: isDark ? 0.18 : 0.08,
                ),
                radius: 12,
                borderColor: AppColors.appleRed.withValues(alpha: 0.3),
              ),
              child: Text(
                _formError!,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.appleRed,
                ),
              ),
            ),
          ],

          const SizedBox(height: 18),
          IosG2Button(
            label: _isEdit ? 'Save Room Changes' : 'Create Room',
            isLoading: _isSaving,
            leadingIcon: _isEdit
                ? CupertinoIcons.checkmark_alt
                : CupertinoIcons.plus,
            onPressed: () async {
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
              if (_selectedRoomTypeId == null || _selectedRoomTypeId! <= 0) {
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
              final deposit = FormValidators.parseMoney(_depositCtrl.text) ?? 0.0;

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
      ),
    );
  }
}

/// Add / Edit Bed G2 Bottom Sheet.
Future<void> showBedEditorSheet({
  required BuildContext context,
  required int propertyId,
  required RoomItemDto room,
  required RoomMasterLookupsDto lookups,
  BedItemDto? existingBed,
  required Future<String?> Function(UpsertBedPayload payload) onSave,
}) {
  final isEdit = existingBed != null;
  return showIosG2BottomSheet<void>(
    context: context,
    title: isEdit
        ? 'Edit Bed ${existingBed.bedNumber}'
        : 'Add Bed to Room ${room.roomNumber}',
    subtitle: '${room.floorName} · ${room.roomTypeName}',
    builder: (_) => _BedEditorSheetBody(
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
          '${room.roomNumber}-${String.fromCharCode(65 + room.beds.length)}',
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IosG2TextField(
            controller: _bedNumCtrl,
            label: 'Bed Code / Label',
            hintText: 'e.g. 101-A, Upper-1',
            prefixIcon: CupertinoIcons.bed_double,
          ),
          const SizedBox(height: 14),
          IosG2TextField(
            controller: _rentCtrl,
            label: 'Monthly Tariff (₹)',
            hintText: '8500',
            prefixIcon: CupertinoIcons.money_dollar,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),

          if (widget.lookups.bedTypes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Bed Type',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: secondaryText,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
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

          const SizedBox(height: 14),
          Text(
            'Bed Status',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: secondaryText,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: BedStatus.values.map((st) {
              final style = BedStatusStyle.of(st, isDark: isDark);
              return _SelectorPill(
                label: st.label,
                selected: _selectedStatus == st,
                accentColor: style.accent,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedStatus = st);
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 14),
          IosG2TextField(
            controller: _notesCtrl,
            label: 'Notes (Optional)',
            hintText: 'Near window, new orthopedic mattress...',
            maxLines: 2,
          ),

          if (_formError != null) ...[
            const SizedBox(height: 12),
            Text(
              _formError!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.appleRed,
              ),
            ),
          ],

          const SizedBox(height: 18),
          IosG2Button(
            label: _isEdit ? 'Save Bed Changes' : 'Add Bed',
            isLoading: _isSaving,
            leadingIcon: _isEdit
                ? CupertinoIcons.checkmark_alt
                : CupertinoIcons.plus,
            onPressed: () async {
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
      ),
    );
  }
}

class _SelectorPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? accentColor;
  final VoidCallback onTap;

  const _SelectorPill({
    required this.label,
    required this.selected,
    this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = accentColor ?? AppColors.brandRose;
    final bg = selected
        ? activeColor.withValues(alpha: isDark ? 0.24 : 0.14)
        : (isDark ? AppColors.darkElevatedSurface : AppColors.lightBackground);
    final border = selected
        ? activeColor
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);
    final fg = selected
        ? activeColor
        : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: AppShapes.decoration(
          color: bg,
          radius: AppShapes.chipRadius,
          borderColor: border,
          borderWidth: selected ? 1.3 : 1,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: fg,
          ),
        ),
      ),
    );
  }
}

extension _StringIfEmptyX on String {
  String ifEmpty(String fallback) => trim().isEmpty ? fallback : this;
}
