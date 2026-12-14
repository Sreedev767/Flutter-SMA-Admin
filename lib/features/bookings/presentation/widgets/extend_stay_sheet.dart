import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/validation/domain/form_validators.dart';
import '../../application/bookings_notifier.dart';
import '../../infrastructure/dtos/booking_dtos.dart';

/// Opens an Apple HIG G2 bottom sheet to extend a resident's stay via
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
  return showIosG2BottomSheet<bool>(
    context: context,
    title: 'Extend Stay',
    subtitle: '${booking.tenantName} · ${booking.roomBedLabel}',
    builder: (sheetContext) {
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
  late DateTime _selectedDate;
  late TextEditingController _rentController;
  final TextEditingController _notesController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final parsedOut = DateTime.tryParse(widget.booking.checkOutDate);
    final base = parsedOut != null && parsedOut.isAfter(DateTime.now())
        ? parsedOut
        : DateTime.now();
    _selectedDate = base.add(const Duration(days: 30));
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

  Future<void> _pickDate() async {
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
                  minimumDate: DateTime.now(),
                  initialDateTime: _selectedDate,
                  onDateTimeChanged: (dt) {
                    setState(() => _selectedDate = dt);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: AppShapes.decoration(
                color: AppColors.appleRed.withValues(alpha: isDark ? 0.2 : 0.1),
                radius: AppShapes.chipRadius,
                borderColor: AppColors.appleRed.withValues(alpha: 0.4),
              ),
              child: Text(
                _errorMessage!,
                style: TextStyle(fontSize: 13, color: textPrimary),
              ),
            ),
            const SizedBox(height: 12),
          ],
          IosG2Card(
            onTap: _pickDate,
            backgroundColor: isDark
                ? AppColors.darkElevatedSurface
                : AppColors.lightBackground,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                const Icon(
                  CupertinoIcons.calendar_badge_plus,
                  color: AppColors.brandRose,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'New Check-Out Date',
                        style: TextStyle(fontSize: 12, color: textSecondary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatDate(_selectedDate),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 16,
                  color: textSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          IosG2TextField(
            controller: _rentController,
            label: 'Monthly Rent (₹)',
            hintText: '8500',
            prefixIcon: CupertinoIcons.money_dollar_circle,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          IosG2TextField(
            controller: _notesController,
            label: 'Notes (Optional)',
            hintText: 'Extension remarks',
            prefixIcon: CupertinoIcons.text_alignleft,
            maxLength: FormValidators.maxNotesLength,
          ),
          const SizedBox(height: 18),
          IosG2Button(
            label: 'Confirm Stay Extension',
            leadingIcon: CupertinoIcons.checkmark_circle_fill,
            isLoading: _isSubmitting,
            onPressed: _isSubmitting ? null : _submit,
          ),
        ],
      ),
    );
  }
}
