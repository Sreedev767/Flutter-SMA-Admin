import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/router/safe_navigation.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../application/rooms_notifier.dart';
import '../../domain/repositories/i_rooms_repository.dart';
import '../../infrastructure/dtos/room_bed_dtos.dart';
import '../widgets/bed_action_sheets.dart';
import '../widgets/bed_status_style.dart';
import '../widgets/room_floor_card.dart';

/// Room Details, Photo Gallery (5 MB / MIME guarded), Beds, and Cleaning History (`/rooms/:roomId`).
class RoomDetailsPage extends ConsumerStatefulWidget {
  final int roomId;

  const RoomDetailsPage({super.key, required this.roomId});

  @override
  ConsumerState<RoomDetailsPage> createState() => _RoomDetailsPageState();
}

class _RoomDetailsPageState extends ConsumerState<RoomDetailsPage> {
  final ImagePicker _picker = ImagePicker();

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

  Future<void> _showPhotoSourceSheet() async {
    HapticFeedback.selectionClick();
    final source = await showIosG2BottomSheet<ImageSource>(
      context: context,
      title: 'Add Room Photo',
      subtitle:
          'We request camera or photo library access only when you upload room photos (JPEG, PNG, or WebP up to 5 MB).',
      builder: (sheetCtx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IosG2Button(
              label: 'Choose from Photo Library',
              leadingIcon: CupertinoIcons.photo_on_rectangle,
              onPressed: () => Navigator.of(sheetCtx).pop(ImageSource.gallery),
            ),
            const SizedBox(height: 10),
            IosG2Button(
              label: 'Take Photo with Camera',
              variant: IosG2ButtonVariant.secondary,
              leadingIcon: CupertinoIcons.camera,
              onPressed: () => Navigator.of(sheetCtx).pop(ImageSource.camera),
            ),
          ],
        );
      },
    );

    if (source == null || !mounted) return;

    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
      );
      if (picked == null || !mounted) return;

      final bytes = await picked.readAsBytes();
      final byteLength = bytes.length;
      final validation = validateRoomImageFile(
        fileName: picked.name,
        byteLength: byteLength,
      );
      if (!validation.isValid) {
        _showSnack(
          validation.errorMessage ?? 'Invalid photo format or size.',
          isError: true,
        );
        return;
      }

      final err = await ref
          .read(roomDetailsNotifierProvider(widget.roomId).notifier)
          .uploadPhoto(
            fileBytes: bytes,
            fileName: picked.name,
            byteLength: byteLength,
          );
      if (err != null) {
        _showSnack(err, isError: true);
      } else {
        _showSnack('Room photo uploaded.');
      }
    } catch (e) {
      _showSnack(
        'Could not access photo: ${e.toString().replaceFirst('Exception: ', '')}',
        isError: true,
      );
    }
  }

  Future<void> _confirmDeletePhoto(RoomImageDto image) async {
    final confirmed = await showArchiveConfirmDialog(
      context: context,
      title: 'Remove Photo?',
      message: 'This photo will be removed from Room media storage.',
      confirmLabel: 'Remove',
    );
    if (!confirmed || !mounted) return;

    final err = await ref
        .read(roomDetailsNotifierProvider(widget.roomId).notifier)
        .deletePhoto(image.fileName);
    if (err != null) {
      _showSnack(err, isError: true);
    } else {
      _showSnack('Photo removed.');
    }
  }

  Future<void> _openEditRoom(
    int propertyId,
    RoomItemDto room,
    RoomMasterLookupsDto lookups,
  ) async {
    final freshLookups =
        (propertyId > 0 && (lookups.floors.isEmpty || lookups.roomTypes.isEmpty))
        ? await ref
              .read(roomsNotifierProvider.notifier)
              .ensureLookupsLoaded(propertyId: propertyId)
        : lookups;
    if (!mounted) return;
    final userId = ref.read(authNotifierProvider).user.userId;
    await showRoomEditorSheet(
      context: context,
      propertyId: propertyId,
      lookups: freshLookups,
      existingRoom: room,
      createdByUserId: userId,
      onReloadLookups: propertyId > 0
          ? () => ref
                .read(roomsNotifierProvider.notifier)
                .ensureLookupsLoaded(propertyId: propertyId, forceRefresh: true)
          : null,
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
            .read(roomDetailsNotifierProvider(widget.roomId).notifier)
            .saveRoom(payload);
        if (err == null) {
          _showSnack('Room ${payload.roomNumber} updated.');
        }
        return err;
      },
    );
  }

  Future<void> _confirmArchiveRoom(RoomItemDto room) async {
    final confirmed = await showArchiveConfirmDialog(
      context: context,
      title: 'Archive Room ${room.roomNumber}?',
      message:
          'Archiving softly disables this room and its vacant beds while preserving all historical bookings and payment records.',
    );
    if (!confirmed || !mounted) return;

    final err = await ref
        .read(roomDetailsNotifierProvider(widget.roomId).notifier)
        .archiveRoom();
    if (!mounted) return;
    if (err != null) {
      _showSnack(err, isError: true);
    } else {
      _showSnack('Room ${room.roomNumber} archived.');
      context.safePop(fallbackRoute: '/bookings?view=board');
    }
  }

  Future<void> _openBedEditor(
    int propertyId,
    RoomItemDto room,
    RoomMasterLookupsDto lookups, {
    BedItemDto? existingBed,
  }) async {
    await showBedEditorSheet(
      context: context,
      propertyId: propertyId,
      room: room,
      lookups: lookups,
      existingBed: existingBed,
      onSave: (payload) async {
        final err = await ref
            .read(roomDetailsNotifierProvider(widget.roomId).notifier)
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
      // `BUG-24`: already inside RoomDetailsPage -> hide redundant View Details CTA.
      onViewRoomDetails: null,
      onCollectRent: () => context.go('/finance?tab=dues'),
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
              'This bed will be softly archived and removed from active inventory.',
        );
        if (!confirmed || !mounted) return;
        final err = await ref
            .read(roomDetailsNotifierProvider(widget.roomId).notifier)
            .archiveBed(bed.bedId);
        if (err != null) {
          _showSnack(err, isError: true);
        } else {
          _showSnack('Bed ${bed.bedNumber} archived.');
        }
      },
      onMarkVacant: bed.status == BedStatus.maintenance
          ? () async {
              final err = await ref
                  .read(roomDetailsNotifierProvider(widget.roomId).notifier)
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
                _showSnack('Bed ${bed.bedNumber} marked Vacant.');
              }
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final detailsState = ref.watch(roomDetailsNotifierProvider(widget.roomId));
    final roomsState = ref.watch(roomsNotifierProvider);
    final activePropertyId = ref.watch(activePropertyIdProvider) ?? 0;

    final room = detailsState.room;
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

    return Scaffold(
      backgroundColor: canvas,
      appBar: IosMinimalAppBar(
        title: room != null ? 'Room ${room.roomNumber}' : 'Room Details',
        subtitle: room != null ? '${room.floorName} · ${room.roomTypeName}' : null,
        actions: [
          if (room != null)
            PermissionGate(
              menuKey: 'assets.rooms',
              action: PermissionActionType.edit,
              hideWhenLocked: true,
              child: IconButton(
                tooltip: 'Edit Room',
                icon: Icon(
                  CupertinoIcons.pencil,
                  size: 20,
                  color: primaryText,
                ),
                onPressed: () =>
                    _openEditRoom(activePropertyId, room, roomsState.lookups),
              ),
            ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverRefreshControl(
            onRefresh: () => ref
                .read(roomDetailsNotifierProvider(widget.roomId).notifier)
                .loadDetails(),
          ),
          if (detailsState.isLoading && room == null)
            const SliverFillRemaining(
              child: Center(child: CupertinoActivityIndicator(radius: 14)),
            )
          else if (room == null)
            SliverFillRemaining(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: IosG2Card(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          CupertinoIcons.exclamationmark_circle,
                          size: 32,
                          color: AppColors.appleRed,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          detailsState.errorMessage ?? 'Room details not found.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: primaryText),
                        ),
                        const SizedBox(height: 14),
                        IosG2Button(
                          label: 'Retry',
                          variant: IosG2ButtonVariant.secondary,
                          onPressed: () => ref
                              .read(
                                roomDetailsNotifierProvider(
                                  widget.roomId,
                                ).notifier,
                              )
                              .loadDetails(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // 1. Room Summary Overview Card
                  IosG2Card(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Room ${room.roomNumber}',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.4,
                                          color: primaryText,
                                        ),
                                      ),
                                      if (room.isAc) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: AppShapes.decoration(
                                            color: AppColors.appleBlue
                                                .withValues(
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
                                  const SizedBox(height: 4),
                                  Text(
                                    '${room.roomTypeName} · ${room.floorName}',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (room.monthlyRent > 0)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    formatInr(room.monthlyRent),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandRose,
                                    ),
                                  ),
                                  Text(
                                    'per month',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        if (room.description != null &&
                            room.description!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            room.description!,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.4,
                              color: secondaryText,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _StatChip(
                              label: 'Capacity',
                              value: '${room.capacity} beds',
                            ),
                            const SizedBox(width: 8),
                            _StatChip(
                              label: 'Vacant',
                              value: '${room.vacantCount}',
                              accent: const Color(0xFF34C759),
                            ),
                            const SizedBox(width: 8),
                            _StatChip(
                              label: 'Occupied',
                              value: '${room.occupiedCount + room.noticeCount}',
                              accent: AppColors.brandRose,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // 2. Room Photo Gallery Section
                  _SectionHeader(
                    title: 'Room Photos',
                    trailing: PermissionGate(
                      menuKey: 'assets.rooms',
                      action: PermissionActionType.edit,
                      hideWhenLocked: true,
                      child: GestureDetector(
                        onTap: detailsState.isUploadingImage
                            ? null
                            : _showPhotoSourceSheet,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (detailsState.isUploadingImage)
                              const CupertinoActivityIndicator(radius: 8)
                            else
                              const Icon(
                                CupertinoIcons.camera_fill,
                                size: 15,
                                color: AppColors.brandRose,
                              ),
                            const SizedBox(width: 5),
                            Text(
                              detailsState.isUploadingImage
                                  ? 'Uploading...'
                                  : 'Add Photo',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandRose,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (detailsState.images.isEmpty)
                    IosG2Card(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: AppShapes.decoration(
                              color: isDark
                                  ? AppColors.darkElevatedSurface
                                  : AppColors.lightBackground,
                              radius: 12,
                            ),
                            child: Icon(
                              CupertinoIcons.photo,
                              size: 22,
                              color: secondaryText,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'No room photos yet',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: primaryText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Upload JPEG, PNG, or WebP photos up to 5 MB.',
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
                    )
                  else
                    SizedBox(
                      height: 132,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: detailsState.images.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (ctx, idx) {
                          final img = detailsState.images[idx];
                          return Stack(
                            children: [
                              ClipPath(
                                clipper: ShapeBorderClipper(
                                  shape: AppShapes.tile(),
                                ),
                                child: Container(
                                  width: 168,
                                  height: 132,
                                  color: isDark
                                      ? AppColors.darkElevatedSurface
                                      : const Color(0xFFE5E5EA),
                                  child: Image.network(
                                    img.url,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Center(
                                      child: Icon(
                                        CupertinoIcons.photo,
                                        color: secondaryText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: PermissionGate(
                                  menuKey: 'assets.rooms',
                                  action: PermissionActionType.delete,
                                  hideWhenLocked: true,
                                  child: GestureDetector(
                                    onTap: () => _confirmDeletePhoto(img),
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.65,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        CupertinoIcons.trash,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 20),

                  // 3. Beds in this Room
                  _SectionHeader(
                    title: 'Beds (${room.beds.length})',
                    trailing: PermissionGate(
                      menuKey: 'assets.rooms',
                      action: PermissionActionType.create,
                      hideWhenLocked: true,
                      child: GestureDetector(
                        onTap: () => _openBedEditor(
                          activePropertyId,
                          room,
                          roomsState.lookups,
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CupertinoIcons.plus,
                              size: 15,
                              color: AppColors.brandRose,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Add Bed',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandRose,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  IosG2Card(
                    padding: const EdgeInsets.all(14),
                    child: room.beds.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              'No beds configured in Room ${room.roomNumber} yet.',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: secondaryText,
                              ),
                            ),
                          )
                        : LayoutBuilder(
                            builder: (ctx, constraints) {
                              final cols = constraints.maxWidth >= 460 ? 3 : 2;
                              const spacing = 10.0;
                              final width =
                                  (constraints.maxWidth -
                                      spacing * (cols - 1)) /
                                  cols;
                              return Wrap(
                                spacing: spacing,
                                runSpacing: spacing,
                                children: [
                                  for (final bed in room.beds)
                                    SizedBox(
                                      width: width,
                                      child: BedSquircleTile(
                                        bed: bed,
                                        onTap: () {
                                          HapticFeedback.lightImpact();
                                          _handleBedTap(
                                            activePropertyId,
                                            room,
                                            bed,
                                            roomsState.lookups,
                                          );
                                        },
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                  ),

                  const SizedBox(height: 20),

                  // 4. Room Cleaning History Timeline
                  const _SectionHeader(title: 'Cleaning & Housekeeping History'),
                  const SizedBox(height: 8),
                  IosG2Card(
                    padding: const EdgeInsets.all(16),
                    child: detailsState.cleaningHistory.isEmpty
                        ? Row(
                            children: [
                              Icon(
                                CupertinoIcons.sparkles,
                                size: 20,
                                color: secondaryText,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'No cleaning records logged for this room yet.',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: secondaryText,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              for (
                                int i = 0;
                                i < detailsState.cleaningHistory.length;
                                i++
                              ) ...[
                                _CleaningTimelineRow(
                                  log: detailsState.cleaningHistory[i],
                                  isLast:
                                      i ==
                                      detailsState.cleaningHistory.length - 1,
                                ),
                              ],
                            ],
                          ),
                  ),

                  const SizedBox(height: 24),

                  // 5. Archive Room (Soft-Delete) Action
                  PermissionGate(
                    menuKey: 'assets.rooms',
                    action: PermissionActionType.delete,
                    hideWhenLocked: true,
                    child: IosG2Button(
                      label: 'Archive Room',
                      variant: IosG2ButtonVariant.destructive,
                      leadingIcon: CupertinoIcons.archivebox,
                      isLoading: detailsState.isMutating,
                      onPressed: () => _confirmArchiveRoom(room),
                    ),
                  ),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color? accent;

  const _StatChip({required this.label, required this.value, this.accent});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg =
        accent ??
        (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);
    final bg = accent != null
        ? accent!.withValues(alpha: isDark ? 0.16 : 0.10)
        : (isDark ? AppColors.darkElevatedSurface : AppColors.lightBackground);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: AppShapes.decoration(color: bg, radius: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CleaningTimelineRow extends StatelessWidget {
  final RoomCleaningLogDto log;
  final bool isLast;

  const _CleaningTimelineRow({required this.log, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final lineColor = isDark
        ? AppColors.darkSeparator
        : AppColors.lightGroupedSeparator;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 4),
                decoration: const BoxDecoration(
                  color: AppColors.appleGreen,
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1.5,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: lineColor,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          log.cleanedBy,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
                        ),
                      ),
                      Text(
                        log.cleanedAt,
                        style: TextStyle(fontSize: 12, color: secondaryText),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    log.notes?.isNotEmpty == true
                        ? '${log.status} · ${log.notes}'
                        : log.status,
                    style: TextStyle(fontSize: 12.5, color: secondaryText),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
