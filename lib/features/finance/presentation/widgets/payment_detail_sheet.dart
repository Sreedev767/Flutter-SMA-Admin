import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design/design.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../../core/validation/domain/form_validators.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../application/finance_notifier.dart';
import '../../infrastructure/dtos/finance_dtos.dart';
import '../../infrastructure/services/finance_pdf_service.dart';

/// Displays a canonical [BottomSheetScaffold] for a ledger transaction with:
/// - Full receipt & GST/invoice details (`GetPaymentDetails`)
/// - Branded PDF Receipt download/share (`FinancePdfService`)
/// - 1-Tap WhatsApp Receipt Share
/// - Immutable Credit-Note Reversal (`POST /api/Payment/ReversePayment`)
///   with mandatory reason and native `CupertinoAlertDialog` confirmation.
Future<void> showPaymentDetailSheet({
  required BuildContext context,
  required PaymentLedgerItemDto payment,
  required String propertyName,
}) {
  return showDesignBottomSheet<void>(
    context: context,
    title: payment.isReversal
        ? 'Credit Note Reversal'
        : (payment.isExpense ? 'Expense Voucher' : 'Payment Receipt'),
    subtitle: payment.receiptNumber,
    bodyBuilder: (_) => _PaymentDetailSheetBody(
      initialPayment: payment,
      propertyName: propertyName,
    ),
  );
}

class _PaymentDetailSheetBody extends ConsumerStatefulWidget {
  final PaymentLedgerItemDto initialPayment;
  final String propertyName;

  const _PaymentDetailSheetBody({
    required this.initialPayment,
    required this.propertyName,
  });

  @override
  ConsumerState<_PaymentDetailSheetBody> createState() =>
      _PaymentDetailSheetBodyState();
}

class _PaymentDetailSheetBodyState
    extends ConsumerState<_PaymentDetailSheetBody> {
  late PaymentLedgerItemDto _payment;
  bool _loadingDetails = false;
  bool _showReverseForm = false;
  bool _isGeneratingPdf = false;
  bool _isReversing = false;
  ReversePaymentResultDto? _reversalResult;
  String? _localError;

  final TextEditingController _reasonCtrl = TextEditingController();
  final TextEditingController _refCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _payment = widget.initialPayment;
    if (_payment.paymentId > 0 && !_payment.queuedOffline) {
      _hydrateDetails();
    }
  }

  Future<void> _hydrateDetails() async {
    setState(() => _loadingDetails = true);
    final fresh = await ref
        .read(financeNotifierProvider.notifier)
        .loadPaymentDetails(_payment.paymentId);
    if (!mounted) return;
    setState(() {
      _loadingDetails = false;
      if (fresh != null) {
        _payment = fresh;
      }
    });
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _downloadReceiptPdf() async {
    HapticFeedback.lightImpact();
    setState(() => _isGeneratingPdf = true);
    try {
      final bytes = await FinancePdfService.buildPaymentReceiptPdf(
        propertyName: widget.propertyName,
        payment: _payment,
      );
      await FinancePdfService.previewOrPrintPdf(
        bytes: bytes,
        name: '${_payment.receiptNumber}.pdf',
      );
    } catch (e) {
      if (mounted) {
        setState(() => _localError = 'Unable to generate PDF receipt: $e');
      }
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  Future<void> _downloadCreditNotePdf() async {
    final rev = _reversalResult;
    if (rev == null) return;
    HapticFeedback.lightImpact();
    setState(() => _isGeneratingPdf = true);
    try {
      final bytes = await FinancePdfService.buildReversalCreditNotePdf(
        propertyName: widget.propertyName,
        originalPayment: _payment,
        reversal: rev,
      );
      await FinancePdfService.previewOrPrintPdf(
        bytes: bytes,
        name: 'CN-${rev.reversalPaymentId}.pdf',
      );
    } catch (e) {
      if (mounted) {
        setState(() => _localError = 'Unable to generate Credit Note PDF: $e');
      }
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  Future<void> _confirmAndReverse() async {
    final reason = _reasonCtrl.text.trim();
    if (reason.length < 3) {
      setState(
        () => _localError =
            'Please enter a clear reversal reason (at least 3 characters).',
      );
      return;
    }
    final lengthErr = FormValidators.firstError([
      () => FormValidators.maxLength(
        reason,
        FormValidators.maxNotesLength,
        label: 'Reversal reason',
      ),
      () => FormValidators.maxLength(
        _refCtrl.text,
        FormValidators.maxShortTextLength,
        label: 'Reference number',
      ),
    ]);
    if (lengthErr != null) {
      setState(() => _localError = lengthErr);
      return;
    }

    HapticFeedback.mediumImpact();
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogCtx) => CupertinoAlertDialog(
        title: const Text('Issue Credit Note Reversal?'),
        content: Text(
          'Settled payments are immutable and never deleted. This will post a '
          'Credit Note reversing ${formatInr(_payment.amount)} for '
          '${_payment.receiptNumber}.\n\nReason: $reason',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Reverse Payment'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isReversing = true;
      _localError = null;
    });

    final result = await ref
        .read(financeNotifierProvider.notifier)
        .reversePayment(
          paymentId: _payment.paymentId,
          reason: reason,
          referenceNo: _refCtrl.text.trim().isEmpty
              ? null
              : _refCtrl.text.trim(),
        );

    if (!mounted) return;
    if (result != null) {
      HapticFeedback.lightImpact();
      setState(() {
        _isReversing = false;
        _reversalResult = result;
        _showReverseForm = false;
        _payment = _payment.copyWith(isReversed: true, status: 'Reversed');
      });
    } else {
      final err = ref.read(financeNotifierProvider).errorMessage;
      setState(() {
        _isReversing = false;
        _localError = err ?? 'Could not reverse this payment.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    final DesignStatusToken amountTone =
        _payment.isReversed || _payment.isReversal
        ? c.danger
        : (_payment.isExpense ? c.warning : c.statusPaid);
    final DormInStatus badgeStatus = _payment.isReversed || _payment.isReversal
        ? DormInStatus.overdue
        : (_payment.queuedOffline ? DormInStatus.due : DormInStatus.paid);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Hero Amount Banner
        AppCard(
          backgroundColor: c.surfaceSecondary,
          radius: DesignRadii.tile,
          padding: DesignSpacing.insetCard,
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: DesignRadii.decoration(
                  color: amountTone.background,
                  radius: DesignRadii.chip,
                  borderColor: amountTone.border,
                ),
                child: Icon(
                  _payment.isReversed || _payment.isReversal
                      ? CupertinoIcons.arrow_uturn_left_circle_fill
                      : (_payment.isExpense
                            ? CupertinoIcons.arrow_up_right_circle_fill
                            : CupertinoIcons.arrow_down_left_circle_fill),
                  color: amountTone.foreground,
                  size: 24,
                ),
              ),
              const SizedBox(width: DesignSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_payment.isExpense || _payment.isReversal ? '-' : '+'}${formatInr(_payment.amount)}',
                      style: t.moneyTitle.copyWith(
                        color: amountTone.foreground,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_payment.paymentMode} / ${_payment.formattedDate}',
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: DesignSpacing.s8),
              StatusChip(
                status: badgeStatus,
                label: _payment.status.toUpperCase(),
                compact: true,
                showDot: false,
              ),
            ],
          ),
        ),

        if (_loadingDetails) ...[
          const SizedBox(height: DesignSpacing.s12),
          const SkeletonPulseScope(child: SkeletonLoader(height: 44)),
        ],

        // Credit Note Confirmation Banner (post-reversal)
        if (_reversalResult != null) ...[
          const SizedBox(height: DesignSpacing.s12),
          AppCard(
            borderColor: c.success.border,
            backgroundColor: c.success.background,
            padding: const EdgeInsets.all(DesignSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      CupertinoIcons.checkmark_seal_fill,
                      color: c.success.foreground,
                      size: 20,
                    ),
                    const SizedBox(width: DesignSpacing.s8),
                    Expanded(
                      child: Text(
                        'Credit Note Issued (#${_reversalResult!.reversalPaymentId})',
                        style: t.bodyStrong.copyWith(color: c.textPrimary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DesignSpacing.s8),
                Text(
                  'Reason: ${_reversalResult!.reason}',
                  style: t.body.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: DesignSpacing.s12),
                AppButton(
                  label: 'Download Credit Note PDF',
                  leadingIcon: CupertinoIcons.doc_text_fill,
                  isLoading: _isGeneratingPdf,
                  expand: true,
                  onPressed: _downloadCreditNotePdf,
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: DesignSpacing.s16),

        // Metadata Rows
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignSpacing.s16,
            vertical: DesignSpacing.s12,
          ),
          child: Column(
            children: [
              _DetailRow(
                label: _payment.isExpense ? 'Description' : 'Resident',
                value: _payment.displayTitle,
              ),
              if (_payment.unitLabel.isNotEmpty)
                _DetailRow(label: 'Room / Bed', value: _payment.unitLabel),
              _DetailRow(label: 'Category', value: _payment.category),
              if (_payment.transactionRef.isNotEmpty)
                _DetailRow(label: 'UTR / Ref', value: _payment.transactionRef),
              if (_payment.invoiceNumber.isNotEmpty)
                _DetailRow(
                  label: 'Invoice No.',
                  value: _payment.invoiceNumber,
                ),
              if (_payment.gstNumber.isNotEmpty)
                _DetailRow(label: 'GSTIN', value: _payment.gstNumber),
              if (_payment.notes.isNotEmpty && !_payment.isExpense)
                _DetailRow(label: 'Notes', value: _payment.notes),
            ],
          ),
        ),

        if (_localError != null) ...[
          const SizedBox(height: DesignSpacing.s12),
          Container(
            padding: const EdgeInsets.all(DesignSpacing.s12),
            decoration: DesignRadii.decoration(
              color: c.danger.background,
              radius: DesignRadii.chip,
              borderColor: c.danger.border,
            ),
            child: Text(
              _localError!,
              style: t.labelCompact.copyWith(color: c.danger.foreground),
            ),
          ),
        ],

        const SizedBox(height: DesignSpacing.s16),

        // Primary PDF & WhatsApp actions
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'PDF Receipt',
                leadingIcon: CupertinoIcons.doc_text_fill,
                isLoading: _isGeneratingPdf,
                expand: true,
                onPressed: _downloadReceiptPdf,
              ),
            ),
            if (!_payment.isExpense) ...[
              const SizedBox(width: DesignSpacing.s12),
              Expanded(
                child: AppButton(
                  label: 'WhatsApp',
                  variant: AppButtonVariant.secondary,
                  leadingIcon: CupertinoIcons.chat_bubble_text_fill,
                  expand: true,
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final launched =
                        await WhatsAppFinanceHelper.sendPaymentReceipt(
                          payment: _payment,
                          propertyName: widget.propertyName,
                        );
                    if (!launched && context.mounted) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Receipt summary copied to clipboard for WhatsApp.',
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ],
        ),

        // Immutable Payment Reversal Flow (NEVER hard-delete)
        if (_payment.canReverse && _reversalResult == null)
          PermissionGate(
            menuKey: 'assets.payments',
            action: PermissionActionType.edit,
            hideWhenLocked: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: DesignSpacing.s12),
                if (!_showReverseForm)
                  AppButton(
                    label: 'Reverse Payment (Credit Note)',
                    variant: AppButtonVariant.secondary,
                    leadingIcon: CupertinoIcons.arrow_uturn_left_circle,
                    expand: true,
                    onPressed: () {
                      setState(() {
                        _showReverseForm = true;
                        _localError = null;
                      });
                    },
                  )
                else ...[
                  AppCard(
                    borderColor: c.danger.border,
                    padding: DesignSpacing.insetCard,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              CupertinoIcons.exclamationmark_shield_fill,
                              size: 18,
                              color: c.danger.foreground,
                            ),
                            const SizedBox(width: DesignSpacing.s8),
                            Expanded(
                              child: Text(
                                'Immutable Credit-Note Reversal',
                                style: t.bodyStrong.copyWith(
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: DesignSpacing.s12),
                        AppTextField(
                          controller: _reasonCtrl,
                          label: 'Mandatory Reversal Reason',
                          hintText:
                              'e.g., Duplicate UPI entry or cheque bounce',
                          prefixIcon: CupertinoIcons.doc_plaintext,
                          maxLines: 2,
                          maxLength: FormValidators.maxNotesLength,
                        ),
                        const SizedBox(height: DesignSpacing.s12),
                        AppTextField(
                          controller: _refCtrl,
                          label: 'Reference No. (Optional)',
                          hintText: 'Bank reversal / credit note ref',
                          prefixIcon: CupertinoIcons.number,
                          maxLength: FormValidators.maxShortTextLength,
                        ),
                        const SizedBox(height: DesignSpacing.s12),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                label: 'Cancel',
                                variant: AppButtonVariant.secondary,
                                expand: true,
                                onPressed: _isReversing
                                    ? null
                                    : () => setState(() {
                                        _showReverseForm = false;
                                        _localError = null;
                                      }),
                              ),
                            ),
                            const SizedBox(width: DesignSpacing.s12),
                            Expanded(
                              child: AppButton(
                                label: 'Issue Credit Note',
                                variant: AppButtonVariant.destructive,
                                isLoading: _isReversing,
                                expand: true,
                                onPressed: _confirmAndReverse,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DesignSpacing.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(label, style: t.body.copyWith(color: c.textSecondary)),
          ),
          const SizedBox(width: DesignSpacing.s8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: t.bodyStrong.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
