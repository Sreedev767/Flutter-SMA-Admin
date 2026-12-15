import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../../../core/design/design.dart';
import '../../../../core/validation/domain/form_validators.dart';
import '../../application/bookings_notifier.dart';
import '../../infrastructure/dtos/booking_dtos.dart';

/// Opens a canonical [BottomSheetScaffold] to extend a resident's stay via
/// `BookingExtensionCheck` + `BookingExtensionConfirm`.
Future<bool?> showExtendStaySheet({
  required BuildContext context,
  required BookingItemDto booking,
  required int propertyId,
  required Future<BookingActionOutcome<void>> Function(
    ExtendBookingPayload payload,
  )
  onConfirmExtend,
}) {
  return showDesignBottomSheet<bool>(
    context: context,
    title: 'Extend Stay',
    subtitle: '${booking.tenantName} · ${booking.roomBedLabel}',
    bodyBuilder: (sheetContext) {
      return _ExtendStayContent(
        booking: booking,
        propertyId: propertyId,
        onConfirmExtend: onConfirmExtend,
      );
    },
  );
}

class _ExtendStayContent extends StatefulWidget {
  final BookingItemDto booking;
  final int propertyId;
  final Future<BookingActionOutcome<void>> Function(
    ExtendBookingPayload payload,
  )
  onConfirmExtend;

  const _ExtendStayContent({
    required this.booking,
    required this.propertyId,
    required this.onConfirmExtend,
  });

  @override
  State<_ExtendStayContent> createState() => _ExtendStayContentState();
}

class _ExtendStayContentState extends State<_ExtendStayContent> {
  late DateTime _referenceDate;
  late DateTime _selectedDate;
  late TextEditingController _rentController;
  final TextEditingController _notesController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final parsedOut = DateTime.tryParse(widget.booking.checkOutDate);
    final now = DateTime.now();
    _referenceDate = parsedOut != null && parsedOut.isAfter(now)
        ? parsedOut
        : now;
    _selectedDate = DatePresetPicker.addOneMonth(_referenceDate);
    _rentController = TextEditingController(
      text: widget.booking.monthlyRent > 0
          ? widget.booking.monthlyRent.round().toString()
          : '',
    );
  }

  @override
  void dispose() {
    _rentController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final rentRaw = _rentController.text;
    final rent = FormValidators.parseMoney(rentRaw);
    final rentError = FormValidators.money(
      rentRaw,
      label: 'Monthly rent',
      min: 0.01,
      required: false,
    );
    final notesError = FormValidators.maxLength(
      _notesController.text,
      FormValidators.maxNotesLength,
      label: 'Notes',
    );
    if (rentError != null || notesError != null) {
      setState(() => _errorMessage = rentError ?? notesError);
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final outcome = await widget.onConfirmExtend(
      ExtendBookingPayload(
        propertyId: widget.propertyId,
        bookingId: widget.booking.bookingId,
        newCheckOutDate: _selectedDate,
        revisedMonthlyRent: rent,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      ),
    );

    if (!mounted) return;
    if (outcome.isSuccess) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _isSubmitting = false;
        _errorMessage =
            outcome.errorMessage ?? 'Could not extend stay. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.all(DesignSpacing.s12),
            decoration: DesignRadii.decoration(
              color: c.danger.background,
              radius: DesignRadii.chip,
              borderColor: c.danger.border,
            ),
            child: Text(
              _errorMessage!,
              style: t.labelCompact.copyWith(color: c.danger.foreground),
            ),
          ),
          const SizedBox(height: DesignSpacing.s12),
        ],
        AppCard(
          backgroundColor: c.surfaceSecondary,
          padding: const EdgeInsets.all(DesignSpacing.s12),
          radius: DesignRadii.tile,
          child: DatePresetPicker(
            label: 'New Check-Out Date',
            selectedDate: _selectedDate,
            referenceDate: _referenceDate,
            firstDate: DateTime.now(),
            onDateChanged: (dt) {
              setState(() => _selectedDate = dt);
            },
          ),
        ),
        const SizedBox(height: DesignSpacing.s12),
        AppTextField(
          controller: _rentController,
          label: 'Monthly Rent (₹)',
          hintText: '8500',
          prefixIcon: CupertinoIcons.money_dollar_circle,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: DesignSpacing.s12),
        AppTextField(
          controller: _notesController,
          label: 'Notes (Optional)',
          hintText: 'Extension remarks',
          prefixIcon: CupertinoIcons.text_alignleft,
          maxLength: FormValidators.maxNotesLength,
          showCharacterCounter: true,
        ),
        const SizedBox(height: DesignSpacing.s16),
        AppButton(
          label: 'Confirm Stay Extension',
          leadingIcon: CupertinoIcons.checkmark_circle_fill,
          isLoading: _isSubmitting,
          expand: true,
          onPressed: _isSubmitting ? null : _submit,
        ),
      ],
    );
  }
}
