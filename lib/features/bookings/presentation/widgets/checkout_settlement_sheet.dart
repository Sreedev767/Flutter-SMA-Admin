import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../application/bookings_notifier.dart';
import '../../domain/services/deposit_settlement_calculator.dart';
import '../../infrastructure/dtos/booking_dtos.dart';
import '../../infrastructure/services/booking_pdf_service.dart';

/// Opens the 1-Tap Check-Out Settlement Sheet with live real-time Security
/// Deposit Settlement math, Standard vs Emergency toggle, and instant
/// Settlement Receipt PDF export after checkout completes.
Future<bool?> showCheckoutSettlementSheet({
  required BuildContext context,
  required BookingItemDto booking,
  required int propertyId,
  required String propertyName,
  required Future<BookingActionOutcome<void>> Function(
    CheckoutBookingPayload payload,
  )
  onConfirmCheckout,
}) {
  return showIosG2BottomSheet<bool>(
    context: context,
    title: 'Check-Out Settlement',
    subtitle: '${booking.tenantName} · ${booking.roomBedLabel}',
    builder: (sheetContext) {
      return _CheckoutSettlementContent(
        booking: booking,
        propertyId: propertyId,
        propertyName: propertyName,
        onConfirmCheckout: onConfirmCheckout,
      );
    },
  );
}

class _CheckoutSettlementContent extends StatefulWidget {
  final BookingItemDto booking;
  final int propertyId;
  final String propertyName;
  final Future<BookingActionOutcome<void>> Function(
    CheckoutBookingPayload payload,
  )
  onConfirmCheckout;

  const _CheckoutSettlementContent({
    required this.booking,
    required this.propertyId,
    required this.propertyName,
    required this.onConfirmCheckout,
  });

  @override
  State<_CheckoutSettlementContent> createState() =>
      _CheckoutSettlementContentState();
}

class _CheckoutSettlementContentState
    extends State<_CheckoutSettlementContent> {
  final TextEditingController _electricityController = TextEditingController(
    text: '0',
  );
  final TextEditingController _damagesController = TextEditingController(
    text: '0',
  );
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _emergencyReasonController =
      TextEditingController();

  bool _isEmergencyCheckout = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  CheckoutBookingPayload? _completedPayload;

  @override
  void dispose() {
    _electricityController.dispose();
    _damagesController.dispose();
    _notesController.dispose();
    _emergencyReasonController.dispose();
    super.dispose();
  }

  double _parseAmount(String text) {
    final cleaned = text.replaceAll(',', '').trim();
    return double.tryParse(cleaned) ?? 0.0;
  }

  DepositSettlementSummary get _liveSummary =>
      DepositSettlementCalculator.calculate(
        securityDepositHeld: widget.booking.securityDeposit,
        pendingRentDues: widget.booking.pendingDues,
        electricityExtraCharges: _parseAmount(_electricityController.text),
        damagesDeductions: _parseAmount(_damagesController.text),
      );

  Future<void> _submitCheckout() async {
    if (_isEmergencyCheckout &&
        _emergencyReasonController.text.trim().isEmpty) {
      setState(() {
        _errorMessage =
            'Please provide a reason for Emergency Check-Out before continuing.';
      });
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final payload = CheckoutBookingPayload(
      propertyId: widget.propertyId,
      bookingId: widget.booking.bookingId,
      roomId: widget.booking.roomId,
      bedId: widget.booking.bedId,
      checkOutDate: DateTime.now(),
      securityDepositHeld: widget.booking.securityDeposit,
      pendingRentDues: widget.booking.pendingDues,
      electricityExtraCharges: _parseAmount(_electricityController.text),
      damagesDeductions: _parseAmount(_damagesController.text),
      deductionNotes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      isEmergencyCheckout: _isEmergencyCheckout,
      emergencyReason: _isEmergencyCheckout
          ? _emergencyReasonController.text.trim()
          : null,
    );

    final outcome = await widget.onConfirmCheckout(payload);
    if (!mounted) return;

    if (outcome.isSuccess) {
      HapticFeedback.heavyImpact();
      setState(() {
        _isSubmitting = false;
        _completedPayload = payload;
      });
    } else {
      setState(() {
        _isSubmitting = false;
        _errorMessage =
            outcome.errorMessage ?? 'Could not complete check-out right now.';
      });
    }
  }

  Future<void> _exportSettlementPdf() async {
    final completed = _completedPayload;
    if (completed == null) return;
    HapticFeedback.lightImpact();
    final bytes = await BookingPdfService.buildCheckoutSettlementPdf(
      propertyName: widget.propertyName,
      booking: widget.booking,
      checkoutPayload: completed,
    );
    await BookingPdfService.previewOrPrintPdf(
      bytes: bytes,
      name: 'DormIn_Settlement_BK${widget.booking.bookingId}.pdf',
    );
  }

  Future<void> _shareWhatsApp() async {
    final completed = _completedPayload;
    if (completed == null) return;
    HapticFeedback.lightImpact();
    final s = completed.settlement;
    final verdict = s.isRefundToTenant
        ? 'Net Refundable: ${formatInr(s.refundableAmount)}'
        : 'Balance Payable: ${formatInr(s.payableByTenantAmount)}';
    final message =
        'DormIn Check-Out Settlement (${widget.propertyName})\n'
        'Tenant: ${widget.booking.tenantName}\n'
        'Unit: ${widget.booking.roomBedLabel}\n'
        'Deposit Held: ${formatInr(s.securityDepositHeld)}\n'
        'Total Deductions: ${formatInr(s.totalDeductions)}\n'
        '$verdict';
    await WhatsAppShareService.shareReceipt(
      phone: widget.booking.tenantPhone,
      message: message,
    );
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

    if (_completedPayload != null) {
      final s = _completedPayload!.settlement;
      final accent = s.isRefundToTenant
          ? AppColors.appleGreen
          : AppColors.appleRed;

      return SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IosG2Card(
              backgroundColor: accent.withValues(alpha: isDark ? 0.16 : 0.08),
              borderColor: accent.withValues(alpha: 0.35),
              child: Column(
                children: [
                  Icon(
                    CupertinoIcons.checkmark_seal_fill,
                    color: accent,
                    size: 42,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Check-Out Completed',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.booking.roomBedLabel} is now released and updated on the Floor Map.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: textSecondary),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: AppShapes.decoration(
                      color: isDark
                          ? AppColors.darkSurface
                          : AppColors.lightSurface,
                      radius: AppShapes.chipRadius,
                      borderColor: accent.withValues(alpha: 0.35),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          s.isRefundToTenant
                              ? 'Net Refundable to Tenant'
                              : 'Balance Payable by Tenant',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          formatInr(
                            s.isRefundToTenant
                                ? s.refundableAmount
                                : s.payableByTenantAmount,
                          ),
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            IosG2Button(
              label: 'Settlement Receipt PDF',
              leadingIcon: CupertinoIcons.doc_text_fill,
              onPressed: _exportSettlementPdf,
            ),
            const SizedBox(height: 10),
            IosG2Button(
              label: 'Share Summary on WhatsApp',
              variant: IosG2ButtonVariant.secondary,
              leadingIcon: CupertinoIcons.paperplane_fill,
              onPressed: _shareWhatsApp,
            ),
            const SizedBox(height: 10),
            IosG2Button(
              label: 'Done',
              variant: IosG2ButtonVariant.ghost,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      );
    }

    final summary = _liveSummary;
    final netColor = summary.isRefundToTenant
        ? AppColors.appleGreen
        : AppColors.appleRed;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_errorMessage != null) ...[
            Container(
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
                      _errorMessage!,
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
            const SizedBox(height: 12),
          ],
          IosG2Card(
            padding: const EdgeInsets.all(16),
            backgroundColor: isDark
                ? AppColors.darkElevatedSurface
                : AppColors.lightBackground,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'LIVE DEPOSIT SETTLEMENT',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                    color: textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                _BreakdownLine(
                  label: 'Security Deposit Held',
                  value: formatInr(summary.securityDepositHeld),
                  valueColor: textPrimary,
                  isBold: true,
                ),
                const SizedBox(height: 8),
                _BreakdownLine(
                  label: '− Pending Rent / Dues',
                  value: '- ${formatInr(summary.pendingRentDues)}',
                  valueColor: summary.pendingRentDues > 0
                      ? AppColors.appleRed
                      : textSecondary,
                ),
                const SizedBox(height: 8),
                _BreakdownLine(
                  label: '− Electricity / Extra Charges',
                  value: '- ${formatInr(summary.electricityExtraCharges)}',
                  valueColor: summary.electricityExtraCharges > 0
                      ? AppColors.appleOrange
                      : textSecondary,
                ),
                const SizedBox(height: 8),
                _BreakdownLine(
                  label: '− Damages / Deductions',
                  value: '- ${formatInr(summary.damagesDeductions)}',
                  valueColor: summary.damagesDeductions > 0
                      ? AppColors.appleOrange
                      : textSecondary,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Divider(
                    height: 1,
                    color: isDark
                        ? AppColors.darkSeparator
                        : AppColors.lightGroupedSeparator,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            summary.isRefundToTenant
                                ? 'Net Refundable to Tenant'
                                : 'Balance Payable by Tenant',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          Text(
                            'Total Deductions: ${formatInr(summary.totalDeductions)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatInr(
                        summary.isRefundToTenant
                            ? summary.refundableAmount
                            : summary.payableByTenantAmount,
                      ),
                      key: const Key('settlement_net_amount_text'),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: netColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: IosG2TextField(
                  key: const Key('checkout_electricity_field'),
                  controller: _electricityController,
                  label: 'Electricity / Extra (₹)',
                  hintText: '0',
                  prefixIcon: CupertinoIcons.bolt_fill,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: IosG2TextField(
                  key: const Key('checkout_damages_field'),
                  controller: _damagesController,
                  label: 'Damages / Deductions (₹)',
                  hintText: '0',
                  prefixIcon: CupertinoIcons.wrench_fill,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          IosG2TextField(
            controller: _notesController,
            label: 'Deduction Notes (Optional)',
            hintText: 'Meter reading, key replacement, cleaning...',
            prefixIcon: CupertinoIcons.text_alignleft,
            maxLines: 2,
          ),
          const SizedBox(height: 14),
          IosG2Card(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            backgroundColor: _isEmergencyCheckout
                ? AppColors.appleRed.withValues(alpha: isDark ? 0.16 : 0.08)
                : (isDark
                      ? AppColors.darkElevatedSurface
                      : AppColors.lightBackground),
            borderColor: _isEmergencyCheckout
                ? AppColors.appleRed.withValues(alpha: 0.4)
                : null,
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.exclamationmark_shield_fill,
                  size: 20,
                  color: _isEmergencyCheckout
                      ? AppColors.appleRed
                      : textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Emergency Check-Out',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      Text(
                        'Immediate release bypassing notice period',
                        style: TextStyle(fontSize: 12, color: textSecondary),
                      ),
                    ],
                  ),
                ),
                CupertinoSwitch(
                  value: _isEmergencyCheckout,
                  activeTrackColor: AppColors.appleRed,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    setState(() => _isEmergencyCheckout = v);
                  },
                ),
              ],
            ),
          ),
          if (_isEmergencyCheckout) ...[
            const SizedBox(height: 12),
            IosG2TextField(
              controller: _emergencyReasonController,
              label: 'Emergency Reason (Required)',
              hintText: 'State reason for immediate check-out',
              prefixIcon: CupertinoIcons.doc_plaintext,
            ),
          ],
          const SizedBox(height: 18),
          IosG2Button(
            label: _isEmergencyCheckout
                ? 'Confirm Emergency Check-Out'
                : 'Confirm Check-Out & Release Bed',
            variant: _isEmergencyCheckout
                ? IosG2ButtonVariant.destructive
                : IosG2ButtonVariant.primary,
            leadingIcon: CupertinoIcons.arrow_right_circle_fill,
            isLoading: _isSubmitting,
            onPressed: _isSubmitting ? null : _submitCheckout,
          ),
        ],
      ),
    );
  }
}

class _BreakdownLine extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool isBold;

  const _BreakdownLine({
    required this.label,
    required this.value,
    required this.valueColor,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
            color: isBold
                ? (isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary)
                : labelColor,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
