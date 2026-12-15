import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design/design.dart';
import '../../../../core/security/kyc_temp_cleaner.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/validation/domain/form_validators.dart';
import '../../../../core/validation/domain/value_objects/aadhaar_number.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../operations/application/operations_notifier.dart';
import '../../../operations/domain/operations_models.dart';
import '../../../properties/application/properties_notifier.dart';
import '../../../rooms/application/rooms_notifier.dart';
import '../../../rooms/infrastructure/dtos/room_bed_dtos.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../application/bookings_notifier.dart';
import '../../domain/services/deposit_settlement_calculator.dart';
import '../../infrastructure/dtos/booking_dtos.dart';
import '../../infrastructure/services/booking_pdf_service.dart';

/// Canonical 3-Step Check-In Wizard (`/bookings/check-in`)
/// with pre-selected Occupancy Board deep-linking, Masked Aadhaar KYC, DPDP
/// Consent, 409 ACID conflict dialog, and instant Branded PDF / WhatsApp Receipt.
class CheckInWizardPage extends ConsumerStatefulWidget {
  final int? preselectedRoomId;
  final int? preselectedBedId;

  const CheckInWizardPage({
    super.key,
    this.preselectedRoomId,
    this.preselectedBedId,
  });

  /// Canonical archetype-aware wizard step labels (`DS-08` fix: never leaks
  /// `'1. Bed'` onto Hotel or Tourist Stay properties).
  static List<String> stepLabelsFor(PropertyType propertyType) {
    return switch (propertyType) {
      PropertyType.hostel => const [
        '1. Bed',
        '2. Resident & KYC',
        '3. Consent',
      ],
      PropertyType.hotel => const ['1. Room', '2. Guest & KYC', '3. Consent'],
      PropertyType.stay => const ['1. Unit', '2. Guest & KYC', '3. Consent'],
    };
  }

  @override
  ConsumerState<CheckInWizardPage> createState() => _CheckInWizardPageState();
}

class _CheckInWizardPageState extends ConsumerState<CheckInWizardPage> {
  int _currentStep = 0;
  int? _selectedRoomId;
  int? _selectedBedId;
  String? _selectedFloorFilter;
  DateTime _checkInDate = DateTime.now();
  DateTime _checkOutDate = DateTime.now().add(const Duration(days: 1));

  final TextEditingController _rentController = TextEditingController();
  final TextEditingController _depositController = TextEditingController();
  final TextEditingController _advanceController = TextEditingController(
    text: '0',
  );

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _emergencyController = TextEditingController();
  final TextEditingController _aadhaarController = TextEditingController();

  String? _kycFilePath;
  Uint8List? _kycFileBytesData;
  String? _kycFileName;
  int? _kycFileBytes;
  String? _kycValidationError;

  bool _consentAccepted = false;
  bool _isSubmitting = false;
  String? _stepError;
  bool _appliedInitialSelection = false;

  bool _digiLockerVerified = false;
  bool _isVerifyingDigiLocker = false;
  String? _digiLockerIssuerToken;
  bool _enforceDigiLockerGate = false;

  // Partial check-in resume state (`BUG-14`): retains created bookingId so retry
  // resumes only the failed KYC/check-in step instead of duplicating InsertBooking.
  BookingCreateResultDto? _resumedBooking;
  bool _resumedKycUploaded = false;
  bool _resumedCheckedIn = false;

  @override
  void initState() {
    super.initState();
    _selectedRoomId = widget.preselectedRoomId;
    _selectedBedId = widget.preselectedBedId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final propId = ref.read(activePropertyIdProvider);
      final roomsState = ref.read(roomsNotifierProvider);
      if (propId != null &&
          propId > 0 &&
          !roomsState.hasLoaded &&
          !roomsState.isLoading) {
        ref.read(roomsNotifierProvider.notifier).loadBoard(propertyId: propId);
      }
    });
  }

  @override
  void dispose() {
    KycTempCleaner.zeroizeBytes(_kycFileBytesData);
    _kycFileBytesData = null;
    _aadhaarController.clear();
    _rentController.dispose();
    _depositController.dispose();
    _advanceController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _emergencyController.dispose();
    _aadhaarController.dispose();
    super.dispose();
  }

  String _activePropertyName(int propertyId) {
    final props = ref.read(propertiesNotifierProvider).properties;
    for (final p in props) {
      if (p.propertyId == propertyId) return p.propertyName;
    }
    return 'DormIn Property';
  }

  void _syncInitialSelection(List<RoomItemDto> rooms) {
    if (_appliedInitialSelection || rooms.isEmpty) return;
    _appliedInitialSelection = true;

    RoomItemDto? matchedRoom;
    BedItemDto? matchedBed;

    if (_selectedRoomId != null && _selectedRoomId! > 0) {
      for (final r in rooms) {
        if (r.roomId == _selectedRoomId) {
          matchedRoom = r;
          break;
        }
      }
    }
    if (matchedRoom != null && _selectedBedId != null && _selectedBedId! > 0) {
      for (final b in matchedRoom.beds) {
        if (b.bedId == _selectedBedId) {
          matchedBed = b;
          break;
        }
      }
    }

    if (matchedRoom == null) {
      for (final r in rooms) {
        final vacant = r.beds.where((b) => b.status == BedStatus.vacant);
        if (vacant.isNotEmpty) {
          matchedRoom = r;
          matchedBed = vacant.first;
          break;
        }
      }
      if (matchedRoom == null && rooms.isNotEmpty) {
        matchedRoom = rooms.first;
        matchedBed = matchedRoom.beds.isNotEmpty ? matchedRoom.beds.first : null;
      }
    }

    if (matchedRoom != null) {
      _selectedRoomId = matchedRoom.roomId;
      _selectedBedId = matchedBed?.bedId ?? _selectedBedId;
      final defaultRent = (matchedBed?.monthlyRent ?? 0) > 0
          ? matchedBed!.monthlyRent
          : matchedRoom.monthlyRent;
      if (_rentController.text.trim().isEmpty && defaultRent > 0) {
        _rentController.text = defaultRent.round().toString();
      }
      if (_depositController.text.trim().isEmpty && defaultRent > 0) {
        _depositController.text = defaultRent.round().toString();
      }
    }
  }

  RoomItemDto? _resolveSelectedRoom(List<RoomItemDto> rooms) {
    if (_selectedRoomId == null) return null;
    for (final r in rooms) {
      if (r.roomId == _selectedRoomId) return r;
    }
    return null;
  }

  BedItemDto? _resolveSelectedBed(List<RoomItemDto> rooms) {
    final room = _resolveSelectedRoom(rooms);
    if (room == null || _selectedBedId == null) return null;
    for (final b in room.beds) {
      if (b.bedId == _selectedBedId) return b;
    }
    return null;
  }

  int get _stayNights {
    final start = DateTime(
      _checkInDate.year,
      _checkInDate.month,
      _checkInDate.day,
    );
    final end = DateTime(
      _checkOutDate.year,
      _checkOutDate.month,
      _checkOutDate.day,
    );
    final diff = end.difference(start).inDays;
    return diff > 0 ? diff : 1;
  }

  Future<void> _openKycSourceSheet() async {
    HapticFeedback.selectionClick();
    final choice = await showDesignBottomSheet<String>(
      context: context,
      title: 'Upload KYC Document',
      subtitle:
          'DPDP Act 2023: Stored privately with 120s signed access. Max 5 MB (JPEG, PNG, WebP, or PDF).',
      bodyBuilder: (sheetCtx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: 'Capture with Camera',
            leadingIcon: CupertinoIcons.camera_fill,
            expand: true,
            onPressed: () => Navigator.of(sheetCtx).pop('camera'),
          ),
          const SizedBox(height: DesignSpacing.s12),
          AppButton(
            label: 'Choose from Photo Library',
            variant: AppButtonVariant.secondary,
            leadingIcon: CupertinoIcons.photo_fill,
            expand: true,
            onPressed: () => Navigator.of(sheetCtx).pop('gallery'),
          ),
          const SizedBox(height: DesignSpacing.s12),
          AppButton(
            label: 'Select PDF or Image File',
            variant: AppButtonVariant.secondary,
            leadingIcon: CupertinoIcons.doc_fill,
            expand: true,
            onPressed: () => Navigator.of(sheetCtx).pop('file'),
          ),
        ],
      ),
    );
    if (choice == null || !mounted) return;

    try {
      Uint8List? bytesData;
      String? name;
      int bytes = 0;

      if (choice == 'camera' || choice == 'gallery') {
        final picker = ImagePicker();
        final picked = await picker.pickImage(
          source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
          imageQuality: 85,
        );
        if (picked == null) return;
        name = picked.name.isNotEmpty
            ? picked.name
            : picked.path.split('/').last.split('\\').last;
        final declaredLength = await picked.length();
        final preValidation = validateKycDocumentFile(
          fileName: name,
          byteLength: declaredLength,
        );
        if (!mounted) return;
        if (!preValidation.isValid) {
          setState(() {
            _kycValidationError = preValidation.errorMessage;
          });
          return;
        }
        bytesData = await picked.readAsBytes();
        bytes = bytesData.length;
      } else {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
          withData: true,
        );
        if (result == null || result.files.isEmpty) return;
        final file = result.files.first;
        name = file.name;
        bytesData = file.bytes;
        bytes = bytesData?.length ?? file.size;
      }

      if (!mounted) return;
      final resolvedName = (name.trim().isNotEmpty)
          ? name.trim()
          : 'kyc_document.jpg';
      final validation = validateKycDocumentFile(
        fileName: resolvedName,
        byteLength: bytes,
      );
      if (!validation.isValid) {
        setState(() {
          _kycValidationError = validation.errorMessage;
        });
        return;
      }
      if (bytesData == null || bytesData.isEmpty) {
        setState(() {
          _kycValidationError =
              'Unable to read bytes from selected KYC document. Please try again.';
        });
        return;
      }

      KycTempCleaner.zeroizeBytes(_kycFileBytesData);
      setState(() {
        _kycFilePath = resolvedName;
        _kycFileBytesData = bytesData;
        _kycFileName = resolvedName;
        _kycFileBytes = bytesData!.length;
        _kycValidationError = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _kycValidationError =
              'Unable to access selected KYC document. Please try again.';
        });
      }
    }
  }

  bool _validateCurrentStep(PropertyType propertyType) {
    setState(() => _stepError = null);
    final isBedLevel = propertyType.usesBedLevelOccupancy;

    if (_currentStep == 0) {
      if (isBedLevel) {
        if (_selectedRoomId == null || _selectedBedId == null) {
          setState(
            () => _stepError = 'Please select a Room and a Vacant Bed first.',
          );
          return false;
        }
      } else {
        if (_selectedRoomId == null) {
          setState(
            () => _stepError = propertyType == PropertyType.stay
                ? 'Please select an available Stay Unit first.'
                : 'Please select an available Room first.',
          );
          return false;
        }
      }
      final rentRaw = _rentController.text;
      final rent = FormValidators.parseMoney(rentRaw) ?? 0;
      if (rent <= 0) {
        setState(
          () => _stepError = propertyType.usesMonthlyRentFlow
              ? 'Please enter a valid Monthly Rent.'
              : 'Please enter a valid Nightly Rate.',
        );
        return false;
      }
      final amountError = FormValidators.firstError([
        () => FormValidators.money(
          rentRaw,
          label: propertyType.usesMonthlyRentFlow
              ? 'Monthly rent'
              : 'Nightly rate',
          min: 0.01,
        ),
        () => FormValidators.money(
          _depositController.text,
          label: 'Security deposit',
          required: false,
        ),
        () => FormValidators.money(
          _advanceController.text,
          label: 'Advance paid',
          required: false,
        ),
      ]);
      if (amountError != null) {
        setState(() => _stepError = amountError);
        return false;
      }
      return true;
    }

    if (_currentStep == 1) {
      if (_nameController.text.trim().length < 2) {
        setState(
          () => _stepError = propertyType.usesMonthlyRentFlow
              ? 'Please enter the resident full name.'
              : 'Please enter the guest full name.',
        );
        return false;
      }
      final nameError = FormValidators.maxLength(
        _nameController.text,
        FormValidators.maxNameLength,
        label: 'Name',
      );
      if (nameError != null) {
        setState(() => _stepError = nameError);
        return false;
      }
      if (FormValidators.mobile(_phoneController.text) != null) {
        setState(
          () => _stepError = 'Please enter a valid 10-digit mobile number.',
        );
        return false;
      }
      final emailError = FormValidators.email(_emailController.text);
      if (emailError != null) {
        setState(() => _stepError = emailError);
        return false;
      }
      final aadhaarRaw = _aadhaarController.text.trim();
      if (aadhaarRaw.isNotEmpty) {
        final aadhaar = AadhaarNumber(aadhaarRaw);
        if (!aadhaar.isValid) {
          setState(
            () => _stepError =
                aadhaar.errorMessage ?? 'Please enter a valid Aadhaar number.',
          );
          return false;
        }
      }
      return true;
    }

    if (!_consentAccepted) {
      setState(
        () => _stepError =
            'Please confirm Property House Rules and DPDP Act 2023 KYC consent.',
      );
      return false;
    }

    if (!ComplianceAndTierGuard.canActivatePhysicalCheckIn(
      digiLockerGateEnabled: _enforceDigiLockerGate,
      isDigiLockerVerified: _digiLockerVerified,
    )) {
      setState(
        () => _stepError =
            'DigiLocker identity verification is required before activating physical check-in.',
      );
      return false;
    }

    return true;
  }

  Future<void> _verifyViaDigiLocker(
    int propertyId,
    PropertyType propertyType,
  ) async {
    final fullName = _nameController.text.trim();
    if (fullName.length < 2) {
      setState(() {
        _stepError = propertyType.usesMonthlyRentFlow
            ? 'Enter resident full name before starting DigiLocker verification.'
            : 'Enter guest full name before starting DigiLocker verification.';
      });
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _isVerifyingDigiLocker = true;
      _stepError = null;
    });
    final repo = ref.read(operationsRepositoryProvider);
    final authUserId = ref.read(authNotifierProvider).user.userId;
    try {
      final result = await repo.completeDigiLockerVerification(
        propertyId: propertyId,
        userId: authUserId,
        verifiedFullName: fullName,
      );
      if (!mounted) return;
      setState(() {
        _isVerifyingDigiLocker = false;
        _digiLockerVerified = result.isVerified;
        _digiLockerIssuerToken = result.isVerified
            ? result.issuerReferenceToken
            : null;
        if (!result.isVerified) {
          _stepError =
              'DigiLocker verification did not succeed. Please try again.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isVerifyingDigiLocker = false;
        _digiLockerVerified = false;
        _digiLockerIssuerToken = null;
        _stepError =
            'DigiLocker verification failed: ${e.toString().replaceFirst('FormatException: ', '')}';
      });
    }
  }

  void _nextStep(PropertyType propertyType) {
    HapticFeedback.selectionClick();
    if (!_validateCurrentStep(propertyType)) return;
    if (_currentStep < 2) {
      setState(() => _currentStep += 1);
    }
  }

  void _previousStep() {
    HapticFeedback.selectionClick();
    if (_currentStep > 0) {
      setState(() {
        _stepError = null;
        _currentStep -= 1;
      });
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go('/bookings');
      }
      return;
    }
    Navigator.of(context).maybePop();
  }

  Future<void> _submitCheckIn(
    int propertyId,
    PropertyType propertyType,
    RoomItemDto? room,
    BedItemDto? bed,
  ) async {
    if (!_validateCurrentStep(propertyType)) return;
    HapticFeedback.mediumImpact();

    setState(() {
      _isSubmitting = true;
      _stepError = null;
    });

    final rent =
        double.tryParse(_rentController.text.replaceAll(',', '').trim()) ?? 0.0;
    final deposit =
        double.tryParse(_depositController.text.replaceAll(',', '').trim()) ??
        0.0;
    final advance =
        double.tryParse(_advanceController.text.replaceAll(',', '').trim()) ??
        0.0;

    final isBedLevel = propertyType.usesBedLevelOccupancy;
    final unitPrefix = propertyType == PropertyType.stay ? 'Unit' : 'Room';
    final resolvedBedId =
        _selectedBedId ??
        room?.beds
            .where((b) => b.status == BedStatus.vacant)
            .firstOrNull
            ?.bedId ??
        room?.beds.firstOrNull?.bedId ??
        0;

    final payload = CreateCheckInBookingPayload(
      propertyId: propertyId,
      roomId: _selectedRoomId!,
      bedId: resolvedBedId,
      checkInDate: _checkInDate,
      expectedCheckOutDate: isBedLevel ? null : _checkOutDate,
      monthlyRent: rent,
      securityDeposit: deposit,
      advancePaid: advance,
      tenantName: _nameController.text.trim(),
      tenantPhone: _phoneController.text.trim(),
      tenantEmail: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      emergencyContact: _emergencyController.text.trim().isEmpty
          ? null
          : _emergencyController.text.trim(),
      aadhaarNumber: _aadhaarController.text.trim().isEmpty
          ? null
          : AadhaarPrivacyHelper.forTransmission(
              _aadhaarController.text.trim(),
              govtIdType: 'Aadhaar',
            ),
      kycFilePath: _kycFilePath,
      kycFileBytesData: _kycFileBytesData,
      kycFileName: _kycFileName,
      kycFileBytes: _kycFileBytes,
      consentAccepted: _consentAccepted,
      immediateCheckIn: true,
      bookingType: switch (propertyType) {
        PropertyType.hostel => 'Monthly',
        PropertyType.hotel => 'Nightly',
        PropertyType.stay => 'Stay',
      },
      existingBookingId: _resumedBooking?.bookingId,
      existingBookingCode: _resumedBooking != null
          ? 'BK-${_resumedBooking!.bookingId}'
          : null,
      existingSessionId: _resumedBooking?.sessionId,
      skipKycUpload: _resumedKycUploaded,
      skipBookingCheckIn: _resumedCheckedIn,
    );

    final outcome = await ref
        .read(bookingsNotifierProvider.notifier)
        .createAndCheckIn(payload);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (outcome.isBedConflict) {
      final conflictTitle = switch (propertyType) {
        PropertyType.hostel => 'Bed Already Occupied',
        PropertyType.hotel => 'Room Already Occupied',
        PropertyType.stay => 'Unit Already Occupied',
      };
      final conflictCta = switch (propertyType) {
        PropertyType.hostel => 'Choose Another Bed',
        PropertyType.hotel => 'Choose Another Room',
        PropertyType.stay => 'Choose Another Unit',
      };
      await showCupertinoDialog<void>(
        context: context,
        builder: (dialogCtx) => CupertinoAlertDialog(
          title: Text(conflictTitle),
          content: Padding(
            padding: const EdgeInsets.only(top: DesignSpacing.s8),
            child: Text(
              outcome.errorMessage ??
                  'This unit was just reserved by another staff member. Live availability has been refreshed.',
            ),
          ),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(conflictCta),
            ),
          ],
        ),
      );
      if (mounted) {
        setState(() {
          _currentStep = 0;
          _selectedBedId = null;
        });
      }
      return;
    }

    if (!outcome.isSuccess) {
      setState(() {
        if (outcome.partialResult != null &&
            outcome.partialResult!.bookingId > 0) {
          _resumedBooking = outcome.partialResult;
          _resumedKycUploaded = outcome.partialKycUploaded;
          _resumedCheckedIn = outcome.partialCheckedIn;
        }
        _stepError =
            outcome.errorMessage ?? 'Could not complete check-in right now.';
      });
      return;
    }

    _resumedBooking = null;
    _resumedKycUploaded = false;
    _resumedCheckedIn = false;

    HapticFeedback.heavyImpact();
    final created = outcome.data;
    final bookingId = created?.bookingId ?? 0;
    final propertyName = _activePropertyName(propertyId);
    final roomNumber = room?.roomNumber ?? '${_selectedRoomId ?? ''}';
    final bedNumber = bed?.bedNumber ?? '${_selectedBedId ?? ''}';
    final unitSummary = isBedLevel
        ? 'Room $roomNumber · Bed $bedNumber'
        : '$unitPrefix $roomNumber';
    final maskedAadhaar = _aadhaarController.text.trim().isNotEmpty
        ? AadhaarPrivacyHelper.mask(_aadhaarController.text.trim())
        : null;
    // `SEC-06` / `SEC-08`: purge raw Aadhaar text and ephemeral KYC bytes right after submit.
    _aadhaarController.clear();
    KycTempCleaner.zeroizeBytes(_kycFileBytesData);
    _kycFileBytesData = null;
    unawaited(KycTempCleaner.purgeTempDocumentCache());

    await showDesignBottomSheet<void>(
      context: context,
      isDismissible: false,
      title: isBedLevel ? 'Check-In Confirmed' : 'Booking Confirmed',
      subtitle: '$unitSummary assigned',
      bodyBuilder: (sheetCtx) {
        final sc = sheetCtx.designColors;
        final st = sheetCtx.designText;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              backgroundColor: sc.success.background,
              borderColor: sc.success.border,
              child: Column(
                children: [
                  Icon(
                    CupertinoIcons.checkmark_seal_fill,
                    color: sc.success.accent,
                    size: 44,
                  ),
                  const SizedBox(height: DesignSpacing.s12),
                  Text(
                    payload.tenantName,
                    style: st.title.copyWith(color: sc.textPrimary),
                  ),
                  const SizedBox(height: DesignSpacing.s4),
                  Text(
                    'Booking #BK-$bookingId · Checked In',
                    style: st.labelCompact.copyWith(
                      color: sc.success.foreground,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: DesignSpacing.s16),
            AppButton(
              label: 'Download / Preview PDF Receipt',
              leadingIcon: CupertinoIcons.doc_text_fill,
              expand: true,
              onPressed: () async {
                final bytes = await BookingPdfService.buildCheckInReceiptPdf(
                  propertyName: propertyName,
                  bookingId: bookingId,
                  tenantName: payload.tenantName,
                  tenantPhone: payload.tenantPhone,
                  roomNumber: roomNumber,
                  bedNumber: bedNumber,
                  checkInDate: payload.checkInDate,
                  monthlyRent: payload.monthlyRent,
                  securityDeposit: payload.securityDeposit,
                  advancePaid: payload.advancePaid,
                  maskedAadhaar: maskedAadhaar,
                );
                await BookingPdfService.previewOrPrintPdf(
                  bytes: bytes,
                  name: 'DormIn_CheckIn_BK$bookingId.pdf',
                );
              },
            ),
            const SizedBox(height: DesignSpacing.s12),
            AppButton(
              label: 'Share Receipt via WhatsApp',
              variant: AppButtonVariant.secondary,
              leadingIcon: CupertinoIcons.paperplane_fill,
              expand: true,
              onPressed: () async {
                final personLabel = isBedLevel ? 'Resident' : 'Guest';
                final tariffLabel = isBedLevel
                    ? 'Monthly Rent'
                    : 'Nightly Rate';
                final msg =
                    'Welcome to $propertyName!\n'
                    'Booking: BK-$bookingId\n'
                    '$personLabel: ${payload.tenantName}\n'
                    'Unit: $unitSummary\n'
                    '$tariffLabel: ${formatInr(payload.monthlyRent)}\n'
                    'Deposit: ${formatInr(payload.securityDeposit)}\n'
                    'Advance Paid: ${formatInr(payload.advancePaid)}';
                await WhatsAppShareService.shareReceipt(
                  phone: payload.tenantPhone,
                  message: msg,
                );
              },
            ),
            const SizedBox(height: DesignSpacing.s8),
            AppButton(
              label: 'Back to Bookings',
              variant: AppButtonVariant.text,
              expand: true,
              onPressed: () => Navigator.of(sheetCtx).pop(),
            ),
          ],
        );
      },
    );

    if (mounted) {
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        if (router.canPop()) {
          router.pop(true);
        } else {
          router.go('/bookings');
        }
      } else {
        Navigator.of(context).maybePop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    final propertyId = ref.watch(activePropertyIdProvider) ?? 0;
    final propertyType = ref.watch(activePropertyTypeProvider);
    final permissionsAsync = ref.watch(permissionsProvider);
    final roomsState = ref.watch(roomsNotifierProvider);
    final rooms = roomsState.rooms;
    _syncInitialSelection(rooms);

    final selectedRoom = _resolveSelectedRoom(rooms);
    final selectedBed = _resolveSelectedBed(rooms);
    final wizardTitle = switch (propertyType) {
      PropertyType.hostel => 'Resident Check-In',
      PropertyType.hotel => 'Hotel Room Booking',
      PropertyType.stay => 'Tourist Stay Booking',
    };

    return ConnectivityGuard(
      customSkeleton: SingleChildScrollView(
        child: MaxWidthContainer.form(
          padding: const EdgeInsets.all(DesignSpacing.s16),
          child: Column(
            children: [
              OfflineState(
                onRetry: propertyId > 0
                    ? () => ref
                          .read(roomsNotifierProvider.notifier)
                          .loadBoard(propertyId: propertyId, isRefresh: true)
                    : null,
              ),
              const SizedBox(height: DesignSpacing.s16),
              const SkeletonPulseScope(child: SkeletonLoader.card(lines: 4)),
            ],
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: c.background,
        appBar: DrillDownHeader(
          title: wizardTitle,
          subtitle: 'Step ${_currentStep + 1} of 3',
          fallbackRoute: '/bookings',
          onBack: _previousStep,
        ),
        body: permissionsAsync.hasError
            ? MaxWidthContainer.form(
                padding: const EdgeInsets.all(DesignSpacing.s16),
                child: PermissionDeniedState(
                  title: 'Access Restricted',
                  message:
                      'Unable to verify your permissions for booking check-in.',
                  onRetry: () => ref.invalidate(permissionsProvider),
                ),
              )
            : Column(
                children: [
                  MaxWidthContainer.form(
                    padding: const EdgeInsets.fromLTRB(
                      DesignSpacing.s16,
                      DesignSpacing.s12,
                      DesignSpacing.s16,
                      DesignSpacing.s8,
                    ),
                    child: _StepIndicator(
                      currentStep: _currentStep,
                      propertyType: propertyType,
                    ),
                  ),
                  if (_stepError != null)
                    MaxWidthContainer.form(
                      padding: const EdgeInsets.fromLTRB(
                        DesignSpacing.s16,
                        0,
                        DesignSpacing.s16,
                        DesignSpacing.s8,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(DesignSpacing.s12),
                        decoration: DesignRadii.decoration(
                          color: c.danger.background,
                          radius: DesignRadii.chip,
                          borderColor: c.danger.border,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              CupertinoIcons.exclamationmark_triangle_fill,
                              color: c.danger.foreground,
                              size: 18,
                            ),
                            const SizedBox(width: DesignSpacing.s8),
                            Expanded(
                              child: Text(
                                _stepError!,
                                style: t.labelCompact.copyWith(
                                  color: c.danger.foreground,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(
                        top: DesignSpacing.s8,
                        bottom: DesignSpacing.s24,
                      ),
                      child: MaxWidthContainer.form(
                        child: switch (_currentStep) {
                          0 => _buildStep1BedAndTariff(
                            context: context,
                            propertyId: propertyId,
                            propertyType: propertyType,
                            rooms: rooms,
                            isLoadingRooms: roomsState.isLoading,
                            roomsError: roomsState.errorMessage,
                          ),
                          1 => _buildStep2TenantAndKyc(
                            context: context,
                            propertyId: propertyId,
                            propertyType: propertyType,
                          ),
                          _ => _buildStep3ReviewAndConsent(
                            context: context,
                            propertyType: propertyType,
                            selectedRoom: selectedRoom,
                            selectedBed: selectedBed,
                          ),
                        },
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Container(
                      decoration: BoxDecoration(
                        color: c.surface,
                        border: Border(
                          top: BorderSide(color: c.divider, width: 1),
                        ),
                      ),
                      child: MaxWidthContainer.form(
                        padding: const EdgeInsets.fromLTRB(
                          DesignSpacing.s16,
                          DesignSpacing.s12,
                          DesignSpacing.s16,
                          DesignSpacing.s12,
                        ),
                        child: Row(
                          children: [
                            if (_currentStep > 0) ...[
                              Expanded(
                                flex: 2,
                                child: AppButton(
                                  label: 'Back',
                                  variant: AppButtonVariant.secondary,
                                  expand: true,
                                  onPressed: _isSubmitting
                                      ? null
                                      : _previousStep,
                                ),
                              ),
                              const SizedBox(width: DesignSpacing.s12),
                            ],
                            Expanded(
                              flex: 4,
                              child: AppButton(
                                key: Key('wizard_primary_btn_step_$_currentStep'),
                                label: _currentStep < 2
                                    ? 'Continue'
                                    : (propertyType.usesMonthlyRentFlow
                                          ? 'Confirm Check-In'
                                          : 'Confirm Booking'),
                                leadingIcon: _currentStep < 2
                                    ? CupertinoIcons.arrow_right
                                    : CupertinoIcons.checkmark_seal_fill,
                                isLoading: _isSubmitting,
                                expand: true,
                                onPressed: _isSubmitting
                                    ? null
                                    : () {
                                        if (_currentStep < 2) {
                                          _nextStep(propertyType);
                                        } else {
                                          _submitCheckIn(
                                            propertyId,
                                            propertyType,
                                            selectedRoom,
                                            selectedBed,
                                          );
                                        }
                                      },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildStep1BedAndTariff({
    required BuildContext context,
    required int propertyId,
    required PropertyType propertyType,
    required List<RoomItemDto> rooms,
    required bool isLoadingRooms,
    required String? roomsError,
  }) {
    final c = context.designColors;
    final t = context.designText;
    final isBedLevel = propertyType.usesBedLevelOccupancy;
    final unitPrefix = propertyType == PropertyType.stay ? 'Unit' : 'Room';
    final floors = <String>{
      for (final r in rooms)
        if (r.floorName.trim().isNotEmpty) r.floorName.trim(),
    }.toList();

    final visibleRooms = _selectedFloorFilter == null
        ? rooms
        : rooms
              .where((r) => r.floorName.trim() == _selectedFloorFilter)
              .toList();

    final rateValue =
        double.tryParse(_rentController.text.replaceAll(',', '').trim()) ?? 0.0;
    final estimatedStayTotal = rateValue * _stayNights;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                switch (propertyType) {
                  PropertyType.hostel => 'Select Room & Vacant Bed',
                  PropertyType.hotel => 'Select Available Room',
                  PropertyType.stay => 'Select Available Stay Unit',
                },
                style: t.titleSmall.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: DesignSpacing.s4),
              Text(
                isBedLevel
                    ? 'Choose a vacant bed to lock under ACID transaction safety.'
                    : 'Choose a whole ${propertyType == PropertyType.stay ? 'tent, cabin, or villa unit' : 'room'} for this nightly reservation.',
                style: t.body.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: DesignSpacing.s12),
              if (floors.length > 1) ...[
                ChipSelector<String?>.single(
                  scrollable: true,
                  selected: _selectedFloorFilter,
                  options: [
                    const ChipSelectorOption<String?>(
                      value: null,
                      label: 'All Floors',
                    ),
                    for (final floor in floors)
                      ChipSelectorOption<String?>(value: floor, label: floor),
                  ],
                  onChanged: (next) =>
                      setState(() => _selectedFloorFilter = next),
                ),
                const SizedBox(height: DesignSpacing.s12),
              ],
              if (isLoadingRooms && rooms.isEmpty)
                const SkeletonPulseScope(child: SkeletonLoader.card(lines: 3))
              else if (roomsError != null && rooms.isEmpty)
                ErrorState(
                  title: 'Could not load available units',
                  message: roomsError,
                  onRetry: propertyId > 0
                      ? () => ref
                            .read(roomsNotifierProvider.notifier)
                            .loadBoard(propertyId: propertyId, isRefresh: true)
                      : null,
                )
              else if (visibleRooms.isEmpty)
                EmptyState(
                  icon: CupertinoIcons.bed_double_fill,
                  title: 'No Units Available',
                  message: 'No units found for the active property or floor.',
                  actionLabel: _selectedFloorFilter != null
                      ? 'Show All Floors'
                      : null,
                  onAction: _selectedFloorFilter != null
                      ? () => setState(() => _selectedFloorFilter = null)
                      : null,
                )
              else if (!isBedLevel)
                Column(
                  children: visibleRooms.map((room) {
                    final isOccupied = room.beds.any(
                      (b) => b.status == BedStatus.occupied,
                    );
                    if (isOccupied && room.roomId != _selectedRoomId) {
                      return const SizedBox.shrink();
                    }
                    final selected = _selectedRoomId == room.roomId;
                    final primaryBed =
                        room.beds
                            .where((b) => b.status == BedStatus.vacant)
                            .firstOrNull ??
                        room.beds.firstOrNull;
                    final shape = DesignRadii.tileShape(
                      side: BorderSide(
                        color: selected
                            ? c.brandPrimary
                            : c.statusVacant.border,
                        width: selected ? 1.5 : 1,
                      ),
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: DesignSpacing.s12),
                      child: Semantics(
                        button: true,
                        selected: selected,
                        label: '$unitPrefix ${room.roomNumber}',
                        child: DecoratedBox(
                          key: Key('wizard_whole_unit_${room.roomId}'),
                          decoration: ShapeDecoration(
                            color: selected
                                ? c.brandContainer
                                : c.surfaceSecondary,
                            shape: shape,
                          ),
                          child: Material(
                            type: MaterialType.transparency,
                            shape: shape,
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              customBorder: shape,
                              hoverColor: c.interactiveHover,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                final tariff = room.monthlyRent > 0
                                    ? room.monthlyRent
                                    : (primaryBed?.monthlyRent ?? 0);
                                setState(() {
                                  _selectedRoomId = room.roomId;
                                  _selectedBedId = primaryBed?.bedId;
                                  if (tariff > 0) {
                                    _rentController.text = tariff
                                        .round()
                                        .toString();
                                  }
                                });
                              },
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: DesignSpacing.minTouchTarget,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(
                                    DesignSpacing.s12,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        propertyType == PropertyType.stay
                                            ? CupertinoIcons.house_alt_fill
                                            : CupertinoIcons.building_2_fill,
                                        size: 20,
                                        color: selected
                                            ? c.brandText
                                            : c.statusVacant.foreground,
                                      ),
                                      const SizedBox(width: DesignSpacing.s12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '$unitPrefix ${room.roomNumber}${room.roomTypeName.isNotEmpty ? ' · ${room.roomTypeName}' : ''}',
                                              style: t.bodyStrong.copyWith(
                                                color: c.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              [
                                                if (room.floorName.isNotEmpty)
                                                  room.floorName,
                                                if (room.monthlyRent > 0)
                                                  '${formatInr(room.monthlyRent)}/night',
                                              ].join(' · '),
                                              style: t.caption
                                                  .copyWith(
                                                    color: c.textSecondary,
                                                  )
                                                  .tabular,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        selected
                                            ? CupertinoIcons
                                                  .checkmark_circle_fill
                                            : CupertinoIcons.circle,
                                        color: selected
                                            ? c.brandPrimary
                                            : c.textSecondary,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                )
              else
                Column(
                  children: visibleRooms.map((room) {
                    final vacantBeds = room.beds
                        .where(
                          (b) =>
                              b.status == BedStatus.vacant ||
                              b.bedId == _selectedBedId,
                        )
                        .toList();
                    if (vacantBeds.isEmpty) return const SizedBox.shrink();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: DesignSpacing.s12),
                      child: Container(
                        padding: const EdgeInsets.all(DesignSpacing.s12),
                        decoration: DesignRadii.decoration(
                          color: c.surfaceSecondary,
                          radius: DesignRadii.tile,
                          borderColor: _selectedRoomId == room.roomId
                              ? c.brandBorder
                              : c.divider,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Room ${room.roomNumber}${room.floorName.isNotEmpty ? ' · ${room.floorName}' : ''}',
                                    style: t.bodyStrong.copyWith(
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                                StatusChip(
                                  status: DormInStatus.vacant,
                                  label: '${vacantBeds.length} vacant',
                                  compact: true,
                                  showDot: false,
                                ),
                              ],
                            ),
                            const SizedBox(height: DesignSpacing.s8),
                            Wrap(
                              spacing: DesignSpacing.s8,
                              runSpacing: DesignSpacing.s8,
                              children: vacantBeds.map((bed) {
                                final selected =
                                    _selectedRoomId == room.roomId &&
                                    _selectedBedId == bed.bedId;
                                final shape = DesignRadii.chipShape(
                                  side: selected
                                      ? BorderSide.none
                                      : BorderSide(
                                          color: c.statusVacant.border,
                                          width: 1,
                                        ),
                                );
                                return Semantics(
                                  button: true,
                                  selected: selected,
                                  label: 'Bed ${bed.bedNumber}',
                                  child: DecoratedBox(
                                    key: Key('wizard_bed_tile_${bed.bedId}'),
                                    decoration: ShapeDecoration(
                                      color: selected ? null : c.surface,
                                      gradient: selected
                                          ? c.brandGradient
                                          : null,
                                      shape: shape,
                                    ),
                                    child: Material(
                                      type: MaterialType.transparency,
                                      shape: shape,
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        customBorder: shape,
                                        hoverColor: selected
                                            ? c.onBrand.withValues(alpha: 0.12)
                                            : c.interactiveHover,
                                        onTap: () {
                                          HapticFeedback.selectionClick();
                                          final tariff = bed.monthlyRent > 0
                                              ? bed.monthlyRent
                                              : room.monthlyRent;
                                          setState(() {
                                            _selectedRoomId = room.roomId;
                                            _selectedBedId = bed.bedId;
                                            if (tariff > 0) {
                                              _rentController.text = tariff
                                                  .round()
                                                  .toString();
                                              if (_depositController.text
                                                  .trim()
                                                  .isEmpty) {
                                                _depositController.text = tariff
                                                    .round()
                                                    .toString();
                                              }
                                            }
                                          });
                                        },
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            minHeight:
                                                DesignSpacing.minTouchTarget,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: DesignSpacing.s12,
                                              vertical: DesignSpacing.s8,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  CupertinoIcons
                                                      .bed_double_fill,
                                                  size: 14,
                                                  color: selected
                                                      ? c.onBrand
                                                      : c
                                                            .statusVacant
                                                            .foreground,
                                                ),
                                                const SizedBox(
                                                  width: DesignSpacing.s8,
                                                ),
                                                Text(
                                                  'Bed ${bed.bedNumber}',
                                                  style: t.labelCompact
                                                      .copyWith(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: selected
                                                            ? c.onBrand
                                                            : c.textPrimary,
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
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
        const SizedBox(height: DesignSpacing.s16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Stay Dates & Tariff',
                style: t.titleSmall.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: DesignSpacing.s12),
              DatePresetPicker(
                label: 'Check-In Date',
                selectedDate: _checkInDate,
                onDateChanged: (dt) {
                  setState(() {
                    _checkInDate = dt;
                    if (!_checkOutDate.isAfter(_checkInDate)) {
                      _checkOutDate = _checkInDate.add(const Duration(days: 1));
                    }
                  });
                },
              ),
              if (!isBedLevel) ...[
                const SizedBox(height: DesignSpacing.s16),
                DatePresetPicker(
                  key: const Key('wizard_checkout_date_picker'),
                  label: 'Check-Out ($_stayNights N)',
                  selectedDate: _checkOutDate,
                  referenceDate: _checkInDate,
                  firstDate: _checkInDate.add(const Duration(days: 1)),
                  onDateChanged: (dt) {
                    final minOut = _checkInDate.add(const Duration(days: 1));
                    setState(() {
                      _checkOutDate = dt.isAfter(_checkInDate) ? dt : minOut;
                    });
                  },
                ),
              ],
              const SizedBox(height: DesignSpacing.s16),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      key: const Key('wizard_rent_field'),
                      controller: _rentController,
                      label: propertyType.usesMonthlyRentFlow
                          ? 'Monthly Rent (₹)'
                          : 'Nightly Rate (₹)',
                      hintText: propertyType.usesMonthlyRentFlow
                          ? '8500'
                          : '2500',
                      prefixIcon: CupertinoIcons.money_dollar_circle,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: DesignSpacing.s12),
                  Expanded(
                    child: AppTextField(
                      key: const Key('wizard_deposit_field'),
                      controller: _depositController,
                      label: 'Security Deposit (₹)',
                      hintText: '0',
                      prefixIcon: CupertinoIcons.shield_lefthalf_fill,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              if (!isBedLevel && rateValue > 0) ...[
                const SizedBox(height: DesignSpacing.s12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignSpacing.s12,
                    vertical: DesignSpacing.s8,
                  ),
                  decoration: DesignRadii.decoration(
                    color: c.info.background,
                    radius: DesignRadii.chip,
                    borderColor: c.info.border,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$_stayNights night${_stayNights > 1 ? 's' : ''} × ${formatInr(rateValue)}',
                        style: t.labelCompact
                            .copyWith(color: c.info.foreground)
                            .tabular,
                      ),
                      AmountText(
                        amount: estimatedStayTotal,
                        size: AmountTextSize.body,
                        color: c.info.foreground,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: DesignSpacing.s12),
              AppTextField(
                key: const Key('wizard_advance_field'),
                controller: _advanceController,
                label: 'Advance Paid Today (₹)',
                hintText: '0',
                prefixIcon: CupertinoIcons.creditcard_fill,
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep2TenantAndKyc({
    required BuildContext context,
    required int propertyId,
    required PropertyType propertyType,
  }) {
    final c = context.designColors;
    final t = context.designText;
    final aadhaarDigits = AadhaarPrivacyHelper.digitsOnly(
      _aadhaarController.text,
    );
    final aadhaarValid = aadhaarDigits.length == 12;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                propertyType.usesMonthlyRentFlow
                    ? 'Resident Identity'
                    : 'Guest Identity',
                style: t.titleSmall.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: DesignSpacing.s12),
              AppTextField(
                key: const Key('wizard_name_field'),
                controller: _nameController,
                label: 'Full Name *',
                hintText: 'e.g. Aarav Sharma',
                prefixIcon: CupertinoIcons.person_fill,
                maxLength: FormValidators.maxNameLength,
              ),
              const SizedBox(height: DesignSpacing.s12),
              AppTextField(
                key: const Key('wizard_phone_field'),
                controller: _phoneController,
                label: 'Mobile Number *',
                hintText: '10-digit mobile number',
                prefixIcon: CupertinoIcons.phone_fill,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: DesignSpacing.s12),
              AppTextField(
                controller: _emailController,
                label: 'Email Address (Optional)',
                hintText: propertyType.usesMonthlyRentFlow
                    ? 'resident@example.com'
                    : 'guest@example.com',
                prefixIcon: CupertinoIcons.mail_solid,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: DesignSpacing.s12),
              AppTextField(
                controller: _emergencyController,
                label: 'Emergency / Guardian Contact',
                hintText: 'Parent or local guardian phone',
                prefixIcon: CupertinoIcons.person_2_fill,
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
        const SizedBox(height: DesignSpacing.s16),
        AppCard(
          borderColor: _digiLockerVerified ? c.success.border : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    _digiLockerVerified
                        ? CupertinoIcons.checkmark_seal_fill
                        : CupertinoIcons.lock_shield_fill,
                    color: _digiLockerVerified
                        ? c.success.foreground
                        : c.brandText,
                    size: 18,
                  ),
                  const SizedBox(width: DesignSpacing.s8),
                  Expanded(
                    child: Text(
                      'DigiLocker Zero-Raw-ID Verification',
                      style: t.titleSmall.copyWith(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DesignSpacing.s4),
              Text(
                'Zero raw Aadhaar numbers or ID scans are stored locally. Only the verified flag, full name, and issuer token are recorded.',
                style: t.caption.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: DesignSpacing.s12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Require DigiLocker before check-in',
                      style: t.bodyStrong.copyWith(color: c.textPrimary),
                    ),
                  ),
                  Switch.adaptive(
                    value: _enforceDigiLockerGate,
                    activeTrackColor: c.brandPrimary,
                    onChanged: (v) =>
                        setState(() => _enforceDigiLockerGate = v),
                  ),
                ],
              ),
              const SizedBox(height: DesignSpacing.s8),
              if (_digiLockerVerified)
                Container(
                  padding: const EdgeInsets.all(DesignSpacing.s12),
                  decoration: DesignRadii.decoration(
                    color: c.success.background,
                    radius: DesignRadii.chip,
                    borderColor: c.success.border,
                  ),
                  child: Text(
                    'Verified via DigiLocker · Token: ${_digiLockerIssuerToken ?? 'ISSUER-VERIFIED'}',
                    style: t.labelCompact.copyWith(
                      fontWeight: FontWeight.w700,
                      color: c.success.foreground,
                    ),
                  ),
                )
              else
                AppButton(
                  label: 'Verify Identity via DigiLocker',
                  leadingIcon: CupertinoIcons.checkmark_shield_fill,
                  isLoading: _isVerifyingDigiLocker,
                  expand: true,
                  onPressed: _isVerifyingDigiLocker
                      ? null
                      : () => _verifyViaDigiLocker(propertyId, propertyType),
                ),
              const SizedBox(height: DesignSpacing.s16),
              Divider(height: 1, color: c.divider),
              const SizedBox(height: DesignSpacing.s12),
              Text(
                'Optional Masked Aadhaar Reference (DPDP 2023)',
                style: t.bodyStrong.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: DesignSpacing.s8),
              AppTextField(
                key: const Key('wizard_aadhaar_field'),
                controller: _aadhaarController,
                label: '12-Digit Aadhaar Number',
                hintText: 'XXXX XXXX 1234',
                prefixIcon: CupertinoIcons.creditcard,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(12),
                ],
                onChanged: (_) => setState(() {}),
              ),
              if (aadhaarValid) ...[
                const SizedBox(height: DesignSpacing.s8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignSpacing.s12,
                    vertical: DesignSpacing.s8,
                  ),
                  decoration: DesignRadii.decoration(
                    color: c.success.background,
                    radius: DesignRadii.chip,
                    borderColor: c.success.border,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        CupertinoIcons.checkmark_shield_fill,
                        size: 16,
                        color: c.success.foreground,
                      ),
                      const SizedBox(width: DesignSpacing.s8),
                      Expanded(
                        child: Text(
                          'Masked Preview: ${AadhaarPrivacyHelper.mask(aadhaarDigits)}',
                          style: t.labelCompact.copyWith(
                            fontWeight: FontWeight.w700,
                            color: c.success.foreground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: DesignSpacing.s16),
              AppCard(
                onTap: _openKycSourceSheet,
                padding: const EdgeInsets.all(DesignSpacing.s12),
                radius: DesignRadii.tile,
                backgroundColor: c.surfaceSecondary,
                borderColor: _kycFilePath != null ? c.success.border : c.border,
                semanticsLabel: _kycFileName ?? 'Upload KYC ID Document',
                child: Row(
                  children: [
                    Icon(
                      _kycFilePath != null
                          ? CupertinoIcons.doc_checkmark_fill
                          : CupertinoIcons.cloud_upload_fill,
                      color: _kycFilePath != null
                          ? c.success.foreground
                          : c.brandText,
                      size: 22,
                    ),
                    const SizedBox(width: DesignSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _kycFileName ?? 'Upload KYC ID Document (Optional)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodyStrong.copyWith(color: c.textPrimary),
                          ),
                          Text(
                            _kycFileBytes != null
                                ? '${(_kycFileBytes! / 1024).toStringAsFixed(0)} KB · Ready for encrypted upload'
                                : 'JPEG, PNG, WebP, or PDF · Max 5 MB',
                            style: t.caption.copyWith(color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    if (_kycFilePath != null)
                      IconButton(
                        tooltip: 'Remove KYC file',
                        constraints: const BoxConstraints(
                          minWidth: DesignSpacing.minTouchTarget,
                          minHeight: DesignSpacing.minTouchTarget,
                        ),
                        icon: Icon(
                          CupertinoIcons.xmark_circle_fill,
                          size: 18,
                          color: c.textSecondary,
                        ),
                        onPressed: () {
                          KycTempCleaner.zeroizeBytes(_kycFileBytesData);
                          setState(() {
                            _kycFilePath = null;
                            _kycFileBytesData = null;
                            _kycFileName = null;
                            _kycFileBytes = null;
                          });
                        },
                      )
                    else
                      Icon(
                        CupertinoIcons.chevron_right,
                        size: 16,
                        color: c.textSecondary,
                      ),
                  ],
                ),
              ),
              if (_kycValidationError != null) ...[
                const SizedBox(height: DesignSpacing.s8),
                Text(
                  _kycValidationError!,
                  style: t.caption.copyWith(
                    color: c.danger.foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep3ReviewAndConsent({
    required BuildContext context,
    required PropertyType propertyType,
    required RoomItemDto? selectedRoom,
    required BedItemDto? selectedBed,
  }) {
    final c = context.designColors;
    final t = context.designText;
    final isBedLevel = propertyType.usesBedLevelOccupancy;
    final unitPrefix = propertyType == PropertyType.stay ? 'Unit' : 'Room';
    final rent =
        double.tryParse(_rentController.text.replaceAll(',', '').trim()) ?? 0;
    final deposit =
        double.tryParse(_depositController.text.replaceAll(',', '').trim()) ??
        0;
    final advance =
        double.tryParse(_advanceController.text.replaceAll(',', '').trim()) ??
        0;
    final maskedAadhaar = _aadhaarController.text.trim().isNotEmpty
        ? AadhaarPrivacyHelper.mask(_aadhaarController.text.trim())
        : 'Not Provided';

    final consentDescription = isBedLevel
        ? 'I confirm the resident agrees to property house rules, security deposit terms, and encrypted KYC processing under the DPDP Act 2023.'
        : 'I confirm the guest agrees to property rules, booking terms, and encrypted KYC processing under the DPDP Act 2023.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isBedLevel
                    ? 'Check-In Review Summary'
                    : 'Booking Review Summary',
                style: t.titleSmall.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: DesignSpacing.s12),
              _ReviewRow(
                label: 'Unit Assigned',
                value: isBedLevel
                    ? 'Room ${selectedRoom?.roomNumber ?? _selectedRoomId} · Bed ${selectedBed?.bedNumber ?? _selectedBedId}'
                    : '$unitPrefix ${selectedRoom?.roomNumber ?? _selectedRoomId}',
                bold: true,
              ),
              _ReviewRow(
                label: 'Check-In Date',
                value: DatePresetPicker.formatDisplayDate(_checkInDate),
              ),
              if (!isBedLevel)
                _ReviewRow(
                  label: 'Check-Out Date',
                  value:
                      '${DatePresetPicker.formatDisplayDate(_checkOutDate)} ($_stayNights N)',
                ),
              _ReviewRow(
                label: isBedLevel ? 'Resident Name' : 'Guest Name',
                value: _nameController.text.trim(),
              ),
              _ReviewRow(label: 'Mobile', value: _phoneController.text.trim()),
              _ReviewRow(
                label: 'DigiLocker KYC',
                value: _digiLockerVerified
                    ? 'Verified (${_digiLockerIssuerToken ?? 'OK'})'
                    : (_enforceDigiLockerGate
                          ? 'Required (Pending)'
                          : 'Not Verified'),
                bold: true,
                accent: _digiLockerVerified
                    ? c.success.foreground
                    : (_enforceDigiLockerGate ? c.danger.foreground : null),
              ),
              _ReviewRow(
                key: const Key('wizard_review_masked_aadhaar'),
                label: 'Aadhaar KYC',
                value: maskedAadhaar,
                bold: true,
              ),
              if (_kycFileName != null)
                _ReviewRow(label: 'KYC File', value: _kycFileName!),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: DesignSpacing.s12,
                ),
                child: Divider(height: 1, color: c.divider),
              ),
              if (isBedLevel)
                _ReviewRow(
                  label: 'Monthly Rent',
                  value: formatInr(rent),
                  tabular: true,
                )
              else ...[
                _ReviewRow(
                  label: 'Nightly Rate',
                  value: formatInr(rent),
                  tabular: true,
                ),
                _ReviewRow(
                  label: 'Stay Total ($_stayNights N)',
                  value: formatInr(rent * _stayNights),
                  bold: true,
                  tabular: true,
                ),
              ],
              _ReviewRow(
                label: 'Security Deposit',
                value: formatInr(deposit),
                tabular: true,
              ),
              _ReviewRow(
                label: 'Advance Paid',
                value: formatInr(advance),
                bold: true,
                tabular: true,
                accent: c.success.foreground,
              ),
            ],
          ),
        ),
        const SizedBox(height: DesignSpacing.s16),
        AppCard(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _consentAccepted = !_consentAccepted);
          },
          borderColor: _consentAccepted ? c.success.border : null,
          backgroundColor: _consentAccepted ? c.success.background : null,
          semanticsLabel: 'Digital House Rules and DPDP Act 2023 Consent',
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                _consentAccepted
                    ? CupertinoIcons.checkmark_square_fill
                    : CupertinoIcons.square,
                key: const Key('wizard_consent_checkbox'),
                color: _consentAccepted
                    ? c.success.foreground
                    : c.textSecondary,
                size: 24,
              ),
              const SizedBox(width: DesignSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Digital House Rules & DPDP Act 2023 Consent',
                      style: t.bodyStrong.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: DesignSpacing.s4),
                    Text(
                      consentDescription,
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  final PropertyType propertyType;

  const _StepIndicator({required this.currentStep, required this.propertyType});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final labels = CheckInWizardPage.stepLabelsFor(propertyType);

    return Row(
      children: List.generate(labels.length, (index) {
        final active = index == currentStep;
        final completed = index < currentStep;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index < labels.length - 1 ? DesignSpacing.s8 : 0,
            ),
            child: Semantics(
              label:
                  '${labels[index]}${active ? ', current step' : (completed ? ', completed' : '')}',
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: DesignSpacing.s8,
                  horizontal: DesignSpacing.s8,
                ),
                decoration: DesignRadii.decoration(
                  color: active
                      ? null
                      : completed
                      ? c.success.background
                      : c.surface,
                  gradient: active ? c.brandGradient : null,
                  radius: DesignRadii.chip,
                  borderColor: active
                      ? null
                      : (completed ? c.success.border : c.divider),
                ),
                child: Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: active
                        ? c.onBrand
                        : completed
                        ? c.success.foreground
                        : c.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final bool tabular;
  final Color? accent;

  const _ReviewRow({
    super.key,
    required this.label,
    required this.value,
    this.bold = false,
    this.tabular = false,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final valueStyle = (bold ? t.bodyStrong : t.body).copyWith(
      color: accent ?? c.textPrimary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DesignSpacing.s4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: t.body.copyWith(color: c.textSecondary)),
          const SizedBox(width: DesignSpacing.s12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: tabular ? valueStyle.tabular : valueStyle,
            ),
          ),
        ],
      ),
    );
  }
}
