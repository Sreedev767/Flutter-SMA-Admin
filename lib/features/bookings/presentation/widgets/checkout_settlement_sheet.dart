import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design/design.dart';
import '../../../../core/validation/domain/form_validators.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../application/bookings_notifier.dart';
import '../../domain/services/deposit_settlement_calculator.dart';
import '../../infrastructure/dtos/booking_dtos.dart';
import '../../infrastructure/services/booking_pdf_service.dart';

/// Opens the 1-Tap Check-Out Settlement Sheet (`BottomSheetScaffold`) with
/// live real-time Security Deposit Settlement math, Standard vs Emergency
/// toggle, and instant Settlement Receipt PDF export after checkout completes.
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
  return showDesignBottomSheet<bool>(
    context: context,
    title: 'Check-Out Settlement',
    subtitle: '${booking.tenantName} · ${booking.roomBedLabel}',
    bodyBuilder: (sheetContext) {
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

    final validationError = FormValidators.firstError([
      () => FormValidators.money(
        _electricityController.text,
        label: 'Electricity / extra charges',
        required: false,
      ),
      () => FormValidators.money(
        _damagesController.text,
        label: 'Damages / deductions',
        required: false,
      ),
      () => FormValidators.maxLength(
        _notesController.text,
        FormValidators.maxNotesLength,
        label: 'Deduction notes',
      ),
    ]);
    if (validationError != null) {
      setState(() => _errorMessage = validationError);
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
    final c = context.designColors;
    final t = context.designText;

    if (_completedPayload != null) {
      final s = _completedPayload!.settlement;
      final tone = s.isRefundToTenant ? c.success : c.danger;

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            backgroundColor: tone.background,
            borderColor: tone.border,
            child: Column(
              children: [
                Icon(
                  CupertinoIcons.checkmark_seal_fill,
                  color: tone.accent,
                  size: 42,
                ),
                const SizedBox(height: DesignSpacing.s12),
                Text(
                  'Check-Out Completed',
                  style: t.title.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: DesignSpacing.s4),
                Text(
                  '${widget.booking.roomBedLabel} is now released and updated on the Occupancy Board.',
                  textAlign: TextAlign.center,
                  style: t.body.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: DesignSpacing.s16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignSpacing.s12,
                    vertical: DesignSpacing.s12,
                  ),
                  decoration: DesignRadii.decoration(
                    color: c.surface,
                    radius: DesignRadii.chip,
                    borderColor: tone.border,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          s.isRefundToTenant
                              ? 'Net Refundable to Tenant'
                              : 'Balance Payable by Tenant',
                          style: t.labelCompact.copyWith(color: c.textPrimary),
                        ),
                      ),
                      const SizedBox(width: DesignSpacing.s8),
                      AmountText(
                        amount: s.isRefundToTenant
                            ? s.refundableAmount
                            : s.payableByTenantAmount,
                        size: AmountTextSize.title,
                        color: tone.foreground,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignSpacing.s16),
          AppButton(
            label: 'Settlement Receipt PDF',
            leadingIcon: CupertinoIcons.doc_text_fill,
            expand: true,
            onPressed: _exportSettlementPdf,
          ),
          const SizedBox(height: DesignSpacing.s12),
          AppButton(
            label: 'Share Summary on WhatsApp',
            variant: AppButtonVariant.secondary,
            leadingIcon: CupertinoIcons.paperplane_fill,
            expand: true,
            onPressed: _shareWhatsApp,
          ),
          const SizedBox(height: DesignSpacing.s8),
          AppButton(
            label: 'Done',
            variant: AppButtonVariant.text,
            expand: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      );
    }

    final summary = _liveSummary;
    final netTone = summary.isRefundToTenant ? c.success : c.danger;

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
                    _errorMessage!,
                    style: t.labelCompact.copyWith(color: c.danger.foreground),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignSpacing.s12),
        ],
        AppCard(
          padding: DesignSpacing.insetCard,
          backgroundColor: c.surfaceSecondary,
          radius: DesignRadii.tile,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'LIVE DEPOSIT SETTLEMENT',
                style: t.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                  color: c.textSecondary,
                ),
              ),
              const SizedBox(height: DesignSpacing.s12),
              _BreakdownLine(
                label: 'Security Deposit Held',
                value: formatInr(summary.securityDepositHeld),
                valueColor: c.textPrimary,
                isBold: true,
              ),
              const SizedBox(height: DesignSpacing.s8),
              _BreakdownLine(
                label: '− Pending Rent / Dues',
                value: '- ${formatInr(summary.pendingRentDues)}',
                valueColor: summary.pendingRentDues > 0
                    ? c.danger.foreground
                    : c.textSecondary,
              ),
              const SizedBox(height: DesignSpacing.s8),
              _BreakdownLine(
                label: '− Electricity / Extra Charges',
                value: '- ${formatInr(summary.electricityExtraCharges)}',
                valueColor: summary.electricityExtraCharges > 0
                    ? c.warning.foreground
                    : c.textSecondary,
              ),
              const SizedBox(height: DesignSpacing.s8),
              _BreakdownLine(
                label: '− Damages / Deductions',
                value: '- ${formatInr(summary.damagesDeductions)}',
                valueColor: summary.damagesDeductions > 0
                    ? c.warning.foreground
                    : c.textSecondary,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: DesignSpacing.s12,
                ),
                child: Divider(height: 1, color: c.divider),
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
                          style: t.bodyStrong.copyWith(color: c.textPrimary),
                        ),
                        Text(
                          'Total Deductions: ${formatInr(summary.totalDeductions)}',
                          style: t.caption
                              .copyWith(color: c.textSecondary)
                              .tabular,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: DesignSpacing.s8),
                  AmountText(
                    key: const Key('settlement_net_amount_text'),
                    amount: summary.isRefundToTenant
                        ? summary.refundableAmount
                        : summary.payableByTenantAmount,
                    size: AmountTextSize.title,
                    color: netTone.foreground,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: DesignSpacing.s16),
        Row(
          children: [
            Expanded(
              child: AppTextField(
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
            const SizedBox(width: DesignSpacing.s12),
            Expanded(
              child: AppTextField(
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
        const SizedBox(height: DesignSpacing.s12),
        AppTextField(
          controller: _notesController,
          label: 'Deduction Notes (Optional)',
          hintText: 'Meter reading, key replacement, cleaning...',
          prefixIcon: CupertinoIcons.text_alignleft,
          maxLines: 2,
          maxLength: FormValidators.maxNotesLength,
        ),
        const SizedBox(height: DesignSpacing.s16),
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignSpacing.s12,
            vertical: DesignSpacing.s12,
          ),
          radius: DesignRadii.tile,
          backgroundColor: _isEmergencyCheckout
              ? c.danger.background
              : c.surfaceSecondary,
          borderColor: _isEmergencyCheckout ? c.danger.border : c.divider,
          child: Row(
            children: [
              Icon(
                CupertinoIcons.exclamationmark_shield_fill,
                size: 20,
                color: _isEmergencyCheckout
                    ? c.danger.foreground
                    : c.textSecondary,
              ),
              const SizedBox(width: DesignSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emergency Check-Out',
                      style: t.bodyStrong.copyWith(color: c.textPrimary),
                    ),
                    Text(
                      'Immediate release bypassing notice period',
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              CupertinoSwitch(
                value: _isEmergencyCheckout,
                activeTrackColor: c.danger.accent,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  setState(() => _isEmergencyCheckout = v);
                },
              ),
            ],
          ),
        ),
        if (_isEmergencyCheckout) ...[
          const SizedBox(height: DesignSpacing.s12),
          AppTextField(
            controller: _emergencyReasonController,
            label: 'Emergency Reason (Required)',
            hintText: 'State reason for immediate check-out',
            prefixIcon: CupertinoIcons.doc_plaintext,
            maxLength: FormValidators.maxNotesLength,
          ),
        ],
        const SizedBox(height: DesignSpacing.s16),
        AppButton(
          label: _isEmergencyCheckout
              ? 'Confirm Emergency Check-Out'
              : 'Confirm Check-Out & Release Bed',
          variant: _isEmergencyCheckout
              ? AppButtonVariant.destructive
              : AppButtonVariant.primary,
          leadingIcon: CupertinoIcons.arrow_right_circle_fill,
          isLoading: _isSubmitting,
          expand: true,
          onPressed: _isSubmitting ? null : _submitCheckout,
        ),
      ],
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
    final c = context.designColors;
    final t = context.designText;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: (isBold ? t.bodyStrong : t.body).copyWith(
              color: isBold ? c.textPrimary : c.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: DesignSpacing.s8),
        Text(
          value,
          style: (isBold ? t.moneyBody : t.moneyCaption).copyWith(
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
