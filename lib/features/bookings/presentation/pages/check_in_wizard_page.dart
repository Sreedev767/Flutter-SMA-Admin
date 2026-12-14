import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/design_system/design_system.dart';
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

/// Ultra-Premium Apple HIG 3-Step Check-In Wizard (`/bookings/check-in`)
/// with pre-selected Bed Map deep-linking, Masked Aadhaar KYC, DPDP Consent,
/// 409 ACID conflict dialog, and instant Branded PDF / WhatsApp Receipt.
class CheckInWizardPage extends ConsumerStatefulWidget {
  final int? preselectedRoomId;
  final int? preselectedBedId;

  const CheckInWizardPage({
    super.key,
    this.preselectedRoomId,
    this.preselectedBedId,
  });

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

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  Future<void> _pickCheckInDate() async {
    HapticFeedback.selectionClick();
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (popupCtx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          height: 280,
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CupertinoButton(
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        color: AppColors.brandRose,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () => Navigator.of(popupCtx).pop(),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: _checkInDate,
                  onDateTimeChanged: (dt) {
                    setState(() {
                      _checkInDate = dt;
                      if (!_checkOutDate.isAfter(_checkInDate)) {
                        _checkOutDate = _checkInDate.add(
                          const Duration(days: 1),
                        );
                      }
                    });
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickCheckOutDate() async {
    HapticFeedback.selectionClick();
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (popupCtx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final minDate = _checkInDate.add(const Duration(days: 1));
        return Container(
          height: 280,
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CupertinoButton(
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        color: AppColors.brandRose,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () => Navigator.of(popupCtx).pop(),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  minimumDate: minDate,
                  initialDateTime: _checkOutDate.isAfter(_checkInDate)
                      ? _checkOutDate
                      : minDate,
                  onDateTimeChanged: (dt) => setState(() => _checkOutDate = dt),
                ),
              ),
            ],
          ),
        );
      },
    );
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
    final choice = await showIosG2BottomSheet<String>(
      context: context,
      title: 'Upload Tenant KYC Document',
      subtitle:
          'DPDP Act 2023: Stored privately with 120s signed access. Max 5 MB (JPEG, PNG, WebP, or PDF).',
      builder: (sheetCtx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IosG2Button(
            label: 'Capture with Camera',
            leadingIcon: CupertinoIcons.camera_fill,
            onPressed: () => Navigator.of(sheetCtx).pop('camera'),
          ),
          const SizedBox(height: 10),
          IosG2Button(
            label: 'Choose from Photo Library',
            variant: IosG2ButtonVariant.secondary,
            leadingIcon: CupertinoIcons.photo_fill,
            onPressed: () => Navigator.of(sheetCtx).pop('gallery'),
          ),
          const SizedBox(height: 10),
          IosG2Button(
            label: 'Select PDF or Image File',
            variant: IosG2ButtonVariant.secondary,
            leadingIcon: CupertinoIcons.doc_fill,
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
      final resolvedName =
          (name.trim().isNotEmpty) ? name.trim() : 'kyc_document.jpg';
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

  Future<void> _verifyViaDigiLocker(int propertyId) async {
    final fullName = _nameController.text.trim();
    if (fullName.length < 2) {
      setState(() {
        _stepError = 'Enter resident full name before starting DigiLocker verification.';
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
    } else {
      Navigator.of(context).maybePop();
    }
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
    final resolvedBedId = _selectedBedId ??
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
      await showCupertinoDialog<void>(
        context: context,
        builder: (dialogCtx) => CupertinoAlertDialog(
          title: const Text('Bed Already Occupied'),
          content: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              outcome.errorMessage ??
                  'This bed was just reserved by another staff member. Live bed availability has been refreshed.',
            ),
          ),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Choose Another Bed'),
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
    final maskedAadhaar = _aadhaarController.text.trim().isNotEmpty
        ? AadhaarPrivacyHelper.mask(_aadhaarController.text.trim())
        : null;
    // `SEC-06` / `SEC-08`: purge raw Aadhaar text and ephemeral KYC bytes right after submit.
    _aadhaarController.clear();
    KycTempCleaner.zeroizeBytes(_kycFileBytesData);
    _kycFileBytesData = null;
    unawaited(KycTempCleaner.purgeTempDocumentCache());

    await showIosG2BottomSheet<void>(
      context: context,
      isDismissible: false,
      title: 'Check-In Confirmed',
      subtitle: 'Room $roomNumber · Bed $bedNumber assigned',
      builder: (sheetCtx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IosG2Card(
            backgroundColor: AppColors.appleGreen.withValues(alpha: 0.10),
            borderColor: AppColors.appleGreen.withValues(alpha: 0.35),
            child: Column(
              children: [
                const Icon(
                  CupertinoIcons.checkmark_seal_fill,
                  color: AppColors.appleGreen,
                  size: 44,
                ),
                const SizedBox(height: 10),
                Text(
                  payload.tenantName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Booking #BK-$bookingId · Checked In',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.appleGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          IosG2Button(
            label: 'Download / Preview PDF Receipt',
            leadingIcon: CupertinoIcons.doc_text_fill,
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
          const SizedBox(height: 10),
          IosG2Button(
            label: 'Share Receipt via WhatsApp',
            variant: IosG2ButtonVariant.secondary,
            leadingIcon: CupertinoIcons.paperplane_fill,
            onPressed: () async {
              final msg =
                  'Welcome to $propertyName!\n'
                  'Booking: BK-$bookingId\n'
                  'Resident: ${payload.tenantName}\n'
                  'Unit: Room $roomNumber · Bed $bedNumber\n'
                  'Monthly Rent: ${formatInr(payload.monthlyRent)}\n'
                  'Deposit: ${formatInr(payload.securityDeposit)}\n'
                  'Advance Paid: ${formatInr(payload.advancePaid)}';
              await WhatsAppShareService.shareReceipt(
                phone: payload.tenantPhone,
                message: msg,
              );
            },
          ),
          const SizedBox(height: 10),
          IosG2Button(
            label: 'Back to Bookings',
            variant: IosG2ButtonVariant.ghost,
            onPressed: () {
              Navigator.of(sheetCtx).pop();
            },
          ),
        ],
      ),
    );

    if (mounted) {
      Navigator.of(context).maybePop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvasBg = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final propertyId = ref.watch(activePropertyIdProvider) ?? 0;
    final propertyType = ref.watch(activePropertyTypeProvider);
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

    return Scaffold(
      backgroundColor: canvasBg,
      appBar: IosMinimalAppBar(
        title: wizardTitle,
        subtitle: 'Step ${_currentStep + 1} of 3',
        onBack: _previousStep,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: _StepIndicator(currentStep: _currentStep),
          ),
          if (_stepError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: AppShapes.decoration(
                  color: AppColors.appleRed.withValues(
                    alpha: isDark ? 0.2 : 0.1,
                  ),
                  radius: AppShapes.chipRadius,
                  borderColor: AppColors.appleRed.withValues(alpha: 0.4),
                ),
                child: Row(
                  children: [
                    const Icon(
                      CupertinoIcons.exclamationmark_triangle_fill,
                      color: AppColors.appleRed,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _stepError!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              child: switch (_currentStep) {
                0 => _buildStep1BedAndTariff(
                  propertyType: propertyType,
                  rooms: rooms,
                  isLoadingRooms: roomsState.isLoading,
                  selectedRoom: selectedRoom,
                  selectedBed: selectedBed,
                  isDark: isDark,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
                1 => _buildStep2TenantAndKyc(
                  propertyType: propertyType,
                  isDark: isDark,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
                _ => _buildStep3ReviewAndConsent(
                  propertyType: propertyType,
                  selectedRoom: selectedRoom,
                  selectedBed: selectedBed,
                  isDark: isDark,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                border: Border(
                  top: BorderSide(
                    color: isDark
                        ? AppColors.darkSeparator
                        : AppColors.lightGroupedSeparator,
                    width: 0.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  if (_currentStep > 0) ...[
                    Expanded(
                      flex: 2,
                      child: IosG2Button(
                        label: 'Back',
                        variant: IosG2ButtonVariant.secondary,
                        onPressed: _isSubmitting ? null : _previousStep,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 4,
                    child: IosG2Button(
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
        ],
      ),
    );
  }

  Widget _buildStep1BedAndTariff({
    required PropertyType propertyType,
    required List<RoomItemDto> rooms,
    required bool isLoadingRooms,
    required RoomItemDto? selectedRoom,
    required BedItemDto? selectedBed,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
  }) {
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
        IosG2Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                switch (propertyType) {
                  PropertyType.hostel => 'Select Room & Vacant Bed',
                  PropertyType.hotel => 'Select Available Room',
                  PropertyType.stay => 'Select Available Stay Unit',
                },
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isBedLevel
                    ? 'Choose a vacant bed to lock under ACID transaction safety.'
                    : 'Choose a whole ${propertyType == PropertyType.stay ? 'tent, cabin, or villa unit' : 'room'} for this nightly reservation.',
                style: TextStyle(fontSize: 13, color: textSecondary),
              ),
              const SizedBox(height: 12),
              if (floors.length > 1) ...[
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FloorPill(
                        label: 'All Floors',
                        selected: _selectedFloorFilter == null,
                        onTap: () =>
                            setState(() => _selectedFloorFilter = null),
                      ),
                      const SizedBox(width: 8),
                      for (final floor in floors) ...[
                        _FloorPill(
                          label: floor,
                          selected: _selectedFloorFilter == floor,
                          onTap: () =>
                              setState(() => _selectedFloorFilter = floor),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (isLoadingRooms && rooms.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: CupertinoActivityIndicator()),
                )
              else if (visibleRooms.isEmpty)
                Text(
                  'No units found for the active property.',
                  style: TextStyle(fontSize: 13.5, color: textSecondary),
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
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GestureDetector(
                        key: Key('wizard_whole_unit_${room.roomId}'),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          final tariff = room.monthlyRent > 0
                              ? room.monthlyRent
                              : (primaryBed?.monthlyRent ?? 0);
                          setState(() {
                            _selectedRoomId = room.roomId;
                            _selectedBedId = primaryBed?.bedId;
                            if (tariff > 0) {
                              _rentController.text = tariff.round().toString();
                            }
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.all(13),
                          decoration: AppShapes.decoration(
                            color: selected
                                ? AppColors.brandRose.withValues(
                                    alpha: isDark ? 0.20 : 0.08,
                                  )
                                : (isDark
                                      ? AppColors.darkElevatedSurface
                                      : AppColors.lightBackground),
                            radius: AppShapes.tileRadius,
                            borderColor: selected
                                ? AppColors.brandRose
                                : AppColors.appleGreen.withValues(alpha: 0.30),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                propertyType == PropertyType.stay
                                    ? CupertinoIcons.house_alt_fill
                                    : CupertinoIcons.building_2_fill,
                                size: 20,
                                color: selected
                                    ? AppColors.brandRose
                                    : AppColors.appleGreen,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '$unitPrefix ${room.roomNumber}${room.roomTypeName.isNotEmpty ? ' · ${room.roomTypeName}' : ''}',
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: textPrimary,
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
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                selected
                                    ? CupertinoIcons.checkmark_circle_fill
                                    : CupertinoIcons.circle,
                                color: selected
                                    ? AppColors.brandRose
                                    : textSecondary,
                                size: 20,
                              ),
                            ],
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
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: AppShapes.decoration(
                          color: isDark
                              ? AppColors.darkElevatedSurface
                              : AppColors.lightBackground,
                          radius: AppShapes.tileRadius,
                          borderColor: _selectedRoomId == room.roomId
                              ? AppColors.brandRose.withValues(alpha: 0.45)
                              : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Room ${room.roomNumber}${room.floorName.isNotEmpty ? ' · ${room.floorName}' : ''}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                  ),
                                ),
                                Text(
                                  '${vacantBeds.length} vacant',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.appleGreen,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: vacantBeds.map((bed) {
                                final selected =
                                    _selectedRoomId == room.roomId &&
                                    _selectedBedId == bed.bedId;
                                return GestureDetector(
                                  key: Key('wizard_bed_tile_${bed.bedId}'),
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
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: AppShapes.decoration(
                                      color: selected
                                          ? AppColors.brandRose
                                          : (isDark
                                                ? AppColors.darkSurface
                                                : AppColors.lightSurface),
                                      gradient: selected
                                          ? AppColors.brandRoseGradient
                                          : null,
                                      radius: 12,
                                      borderColor: selected
                                          ? null
                                          : AppColors.appleGreen.withValues(
                                              alpha: 0.35,
                                            ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          CupertinoIcons.bed_double_fill,
                                          size: 14,
                                          color: selected
                                              ? Colors.white
                                              : AppColors.appleGreen,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Bed ${bed.bedNumber}',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? Colors.white
                                                : textPrimary,
                                          ),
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
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        IosG2Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Stay Dates & Tariff',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickCheckInDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        decoration: AppShapes.decoration(
                          color: isDark
                              ? AppColors.darkElevatedSurface
                              : AppColors.lightBackground,
                          radius: AppShapes.inputRadius,
                          borderColor: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              CupertinoIcons.calendar,
                              size: 18,
                              color: AppColors.brandRose,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Check-In Date',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: textSecondary,
                                    ),
                                  ),
                                  Text(
                                    _formatDate(_checkInDate),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (!isBedLevel) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        key: const Key('wizard_checkout_date_picker'),
                        onTap: _pickCheckOutDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          decoration: AppShapes.decoration(
                            color: isDark
                                ? AppColors.darkElevatedSurface
                                : AppColors.lightBackground,
                            radius: AppShapes.inputRadius,
                            borderColor: isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                CupertinoIcons.calendar_today,
                                size: 18,
                                color: AppColors.appleBlue,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Check-Out ($_stayNights N)',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: textSecondary,
                                      ),
                                    ),
                                    Text(
                                      _formatDate(_checkOutDate),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: IosG2TextField(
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: IosG2TextField(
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
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: AppShapes.decoration(
                    color: AppColors.appleBlue.withValues(
                      alpha: isDark ? 0.18 : 0.08,
                    ),
                    radius: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$_stayNights night${_stayNights > 1 ? 's' : ''} × ${formatInr(rateValue)}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.appleBlue,
                        ),
                      ),
                      Text(
                        formatInr(estimatedStayTotal),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.appleBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              IosG2TextField(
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
    required PropertyType propertyType,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final aadhaarDigits = AadhaarPrivacyHelper.digitsOnly(
      _aadhaarController.text,
    );
    final aadhaarValid = aadhaarDigits.length == 12;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IosG2Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                propertyType.usesMonthlyRentFlow
                    ? 'Resident Identity'
                    : 'Guest Identity',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              IosG2TextField(
                key: const Key('wizard_name_field'),
                controller: _nameController,
                label: 'Full Name *',
                hintText: 'e.g. Aarav Sharma',
                prefixIcon: CupertinoIcons.person_fill,
              ),
              const SizedBox(height: 12),
              IosG2TextField(
                key: const Key('wizard_phone_field'),
                controller: _phoneController,
                label: 'Mobile Number *',
                hintText: '10-digit mobile number',
                prefixIcon: CupertinoIcons.phone_fill,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              IosG2TextField(
                controller: _emailController,
                label: 'Email Address (Optional)',
                hintText: 'resident@example.com',
                prefixIcon: CupertinoIcons.mail_solid,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              IosG2TextField(
                controller: _emergencyController,
                label: 'Emergency / Guardian Contact',
                hintText: 'Parent or local guardian phone',
                prefixIcon: CupertinoIcons.person_2_fill,
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        IosG2Card(
          borderColor: _digiLockerVerified
              ? AppColors.appleGreen.withValues(alpha: 0.45)
              : null,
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
                        ? AppColors.appleGreen
                        : AppColors.brandRose,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'DigiLocker Zero-Raw-ID Verification',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Zero raw Aadhaar numbers or ID scans are stored locally. Only the verified flag, full name, and issuer token are recorded.',
                style: TextStyle(fontSize: 12.5, color: textSecondary),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Require DigiLocker before check-in',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  Switch.adaptive(
                    value: _enforceDigiLockerGate,
                    onChanged: (v) => setState(() => _enforceDigiLockerGate = v),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_digiLockerVerified)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: AppShapes.decoration(
                    color: AppColors.appleGreen.withValues(alpha: isDark ? 0.16 : 0.08),
                    radius: 10,
                  ),
                  child: Text(
                    'Verified via DigiLocker · Token: ${_digiLockerIssuerToken ?? 'ISSUER-VERIFIED'}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.appleGreen,
                    ),
                  ),
                )
              else
                IosG2Button(
                  label: 'Verify Identity via DigiLocker',
                  leadingIcon: CupertinoIcons.checkmark_shield_fill,
                  isLoading: _isVerifyingDigiLocker,
                  onPressed: _isVerifyingDigiLocker
                      ? null
                      : () => _verifyViaDigiLocker(
                            ref.read(activePropertyIdProvider) ?? 0,
                          ),
                ),
              const SizedBox(height: 14),
              Divider(
                height: 1,
                color: isDark
                    ? AppColors.darkSeparator
                    : AppColors.lightGroupedSeparator,
              ),
              const SizedBox(height: 12),
              Text(
                'Optional Masked Aadhaar Reference (DPDP 2023)',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              IosG2TextField(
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
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: AppShapes.decoration(
                    color: AppColors.appleGreen.withValues(
                      alpha: isDark ? 0.16 : 0.08,
                    ),
                    radius: 10,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        CupertinoIcons.checkmark_shield_fill,
                        size: 16,
                        color: AppColors.appleGreen,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Masked Preview: ${AadhaarPrivacyHelper.mask(aadhaarDigits)}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.appleGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              GestureDetector(
                onTap: _openKycSourceSheet,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppShapes.decoration(
                    color: isDark
                        ? AppColors.darkElevatedSurface
                        : AppColors.lightBackground,
                    radius: AppShapes.tileRadius,
                    borderColor: _kycFilePath != null
                        ? AppColors.appleGreen.withValues(alpha: 0.45)
                        : (isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _kycFilePath != null
                            ? CupertinoIcons.doc_checkmark_fill
                            : CupertinoIcons.cloud_upload_fill,
                        color: _kycFilePath != null
                            ? AppColors.appleGreen
                            : AppColors.brandRose,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _kycFileName ??
                                  'Upload KYC ID Document (Optional)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: textPrimary,
                              ),
                            ),
                            Text(
                              _kycFileBytes != null
                                  ? '${(_kycFileBytes! / 1024).toStringAsFixed(0)} KB · Ready for encrypted upload'
                                  : 'JPEG, PNG, WebP, or PDF · Max 5 MB',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_kycFilePath != null)
                        IconButton(
                          icon: Icon(
                            CupertinoIcons.xmark_circle_fill,
                            size: 18,
                            color: textSecondary,
                          ),
                          onPressed: () {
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
                          color: textSecondary,
                        ),
                    ],
                  ),
                ),
              ),
              if (_kycValidationError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _kycValidationError!,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.appleRed,
                    fontWeight: FontWeight.w500,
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
    required PropertyType propertyType,
    required RoomItemDto? selectedRoom,
    required BedItemDto? selectedBed,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
  }) {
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IosG2Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isBedLevel
                    ? 'Check-In Review Summary'
                    : 'Booking Review Summary',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _ReviewRow(
                label: 'Unit Assigned',
                value: isBedLevel
                    ? 'Room ${selectedRoom?.roomNumber ?? _selectedRoomId} · Bed ${selectedBed?.bedNumber ?? _selectedBedId}'
                    : '$unitPrefix ${selectedRoom?.roomNumber ?? _selectedRoomId}',
                bold: true,
              ),
              _ReviewRow(
                label: 'Check-In Date',
                value: _formatDate(_checkInDate),
              ),
              if (!isBedLevel)
                _ReviewRow(
                  label: 'Check-Out Date',
                  value: '${_formatDate(_checkOutDate)} ($_stayNights N)',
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
                    : (_enforceDigiLockerGate ? 'Required (Pending)' : 'Not Verified'),
                bold: true,
                accent: _digiLockerVerified
                    ? AppColors.appleGreen
                    : (_enforceDigiLockerGate ? AppColors.appleRed : null),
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
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Divider(
                  height: 1,
                  color: isDark
                      ? AppColors.darkSeparator
                      : AppColors.lightGroupedSeparator,
                ),
              ),
              if (isBedLevel)
                _ReviewRow(label: 'Monthly Rent', value: formatInr(rent))
              else ...[
                _ReviewRow(label: 'Nightly Rate', value: formatInr(rent)),
                _ReviewRow(
                  label: 'Stay Total ($_stayNights N)',
                  value: formatInr(rent * _stayNights),
                  bold: true,
                ),
              ],
              _ReviewRow(label: 'Security Deposit', value: formatInr(deposit)),
              _ReviewRow(
                label: 'Advance Paid',
                value: formatInr(advance),
                bold: true,
                accent: AppColors.appleGreen,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        IosG2Card(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _consentAccepted = !_consentAccepted);
          },
          borderColor: _consentAccepted
              ? AppColors.appleGreen.withValues(alpha: 0.45)
              : null,
          backgroundColor: _consentAccepted
              ? AppColors.appleGreen.withValues(alpha: isDark ? 0.14 : 0.06)
              : null,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                _consentAccepted
                    ? CupertinoIcons.checkmark_square_fill
                    : CupertinoIcons.square,
                key: const Key('wizard_consent_checkbox'),
                color: _consentAccepted
                    ? AppColors.appleGreen
                    : textSecondary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Digital House Rules & DPDP Act 2023 Consent',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'I confirm the resident agrees to PG house rules, security deposit terms, and encrypted KYC processing under the DPDP Act 2023.',
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.35,
                        color: textSecondary,
                      ),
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

  const _StepIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const labels = ['1. Bed', '2. Tenant & KYC', '3. Consent'];

    return Row(
      children: List.generate(labels.length, (index) {
        final active = index == currentStep;
        final completed = index < currentStep;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index < labels.length - 1 ? 8 : 0),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              decoration: AppShapes.decoration(
                color: active
                    ? AppColors.brandRose
                    : completed
                    ? AppColors.appleGreen.withValues(
                        alpha: isDark ? 0.22 : 0.12,
                      )
                    : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                gradient: active ? AppColors.brandRoseGradient : null,
                radius: 12,
                borderColor: active
                    ? null
                    : (completed
                          ? AppColors.appleGreen.withValues(alpha: 0.4)
                          : (isDark
                                ? AppColors.darkSeparator
                                : AppColors.lightGroupedSeparator)),
              ),
              child: Text(
                labels[index],
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: active
                      ? Colors.white
                      : completed
                      ? AppColors.appleGreen
                      : (isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _FloorPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FloorPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: AppShapes.decoration(
          color: selected
              ? AppColors.brandRose
              : (isDark
                    ? AppColors.darkElevatedSurface
                    : AppColors.lightBackground),
          radius: 10,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected
                ? Colors.white
                : (isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary),
          ),
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? accent;

  const _ReviewRow({
    super.key,
    required this.label,
    required this.value,
    this.bold = false,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13.5, color: textSecondary)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: accent ?? textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
