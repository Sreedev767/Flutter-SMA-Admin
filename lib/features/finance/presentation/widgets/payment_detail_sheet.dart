import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/components/ios_g2_bottom_sheet.dart';
import '../../../../core/design_system/components/ios_g2_button.dart';
import '../../../../core/design_system/components/ios_g2_card.dart';
import '../../../../core/design_system/components/ios_g2_text_field.dart';
import '../../../../core/design_system/foundation/colors/app_colors.dart';
import '../../../../core/design_system/foundation/shapes/app_shapes.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../application/finance_notifier.dart';
import '../../infrastructure/dtos/finance_dtos.dart';
import '../../infrastructure/services/finance_pdf_service.dart';

/// Displays an Apple HIG G2 bottom sheet for a ledger transaction with:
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
  return showIosG2BottomSheet<void>(
    context: context,
    title: payment.isReversal
        ? 'Credit Note Reversal'
        : (payment.isExpense ? 'Expense Voucher' : 'Payment Receipt'),
    subtitle: payment.receiptNumber,
    builder: (_) => _PaymentDetailSheetBody(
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final surfaceBg = isDark
        ? AppColors.darkElevatedSurface
        : AppColors.lightBackground;

    final amountColor = _payment.isReversed || _payment.isReversal
        ? AppColors.appleRed
        : (_payment.isExpense ? AppColors.appleOrange : AppColors.appleGreen);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Hero Amount Banner
          IosG2Card(
            backgroundColor: surfaceBg,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: ShapeDecoration(
                    color: amountColor.withValues(alpha: isDark ? 0.2 : 0.12),
                    shape: SmoothRectangleBorder(
                      borderRadius: AppShapes.chipBorderRadius,
                    ),
                  ),
                  child: Icon(
                    _payment.isReversed || _payment.isReversal
                        ? CupertinoIcons.arrow_uturn_left_circle_fill
                        : (_payment.isExpense
                              ? CupertinoIcons.arrow_up_right_circle_fill
                              : CupertinoIcons.arrow_down_left_circle_fill),
                    color: amountColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_payment.isExpense || _payment.isReversal ? '-' : '+'}${formatInr(_payment.amount)}',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: amountColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_payment.paymentMode} / ${_payment.formattedDate}',
                        style: TextStyle(fontSize: 13, color: textSecondary),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(
                  label: _payment.status,
                  color: _payment.isReversed || _payment.isReversal
                      ? AppColors.appleRed
                      : (_payment.queuedOffline
                            ? AppColors.appleOrange
                            : AppColors.appleGreen),
                ),
              ],
            ),
          ),

          if (_loadingDetails) ...[
            const SizedBox(height: 10),
            const Center(child: CupertinoActivityIndicator()),
          ],

          // Credit Note Confirmation Banner (post-reversal)
          if (_reversalResult != null) ...[
            const SizedBox(height: 12),
            IosG2Card(
              borderColor: AppColors.appleGreen.withValues(alpha: 0.45),
              backgroundColor: AppColors.appleGreen.withValues(
                alpha: isDark ? 0.16 : 0.08,
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        CupertinoIcons.checkmark_seal_fill,
                        color: AppColors.appleGreen,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Credit Note Issued (#${_reversalResult!.reversalPaymentId})',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Reason: ${_reversalResult!.reason}',
                    style: TextStyle(fontSize: 13, color: textSecondary),
                  ),
                  const SizedBox(height: 12),
                  IosG2Button(
                    label: 'Download Credit Note PDF',
                    leadingIcon: CupertinoIcons.doc_text_fill,
                    height: 44,
                    isLoading: _isGeneratingPdf,
                    onPressed: _downloadCreditNotePdf,
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),

          // Metadata Rows
          IosG2Card(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                  _DetailRow(
                    label: 'UTR / Ref',
                    value: _payment.transactionRef,
                  ),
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
            const SizedBox(height: 10),
            Text(
              _localError!,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.appleRed,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Primary PDF & WhatsApp actions
          Row(
            children: [
              Expanded(
                child: IosG2Button(
                  label: 'PDF Receipt',
                  leadingIcon: CupertinoIcons.doc_text_fill,
                  height: 46,
                  isLoading: _isGeneratingPdf,
                  onPressed: _downloadReceiptPdf,
                ),
              ),
              if (!_payment.isExpense) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: IosG2Button(
                    label: 'WhatsApp',
                    variant: IosG2ButtonVariant.secondary,
                    leadingIcon: CupertinoIcons.chat_bubble_text_fill,
                    height: 46,
                    onPressed: () async {
                      HapticFeedback.lightImpact();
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
                  const SizedBox(height: 12),
                  if (!_showReverseForm)
                    IosG2Button(
                      label: 'Reverse Payment (Credit Note)',
                      variant: IosG2ButtonVariant.secondary,
                      leadingIcon: CupertinoIcons.arrow_uturn_left_circle,
                      height: 46,
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _showReverseForm = true;
                          _localError = null;
                        });
                      },
                    )
                  else ...[
                    IosG2Card(
                      borderColor: AppColors.appleRed.withValues(alpha: 0.35),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                CupertinoIcons.exclamationmark_shield_fill,
                                size: 18,
                                color: AppColors.appleRed,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Immutable Credit-Note Reversal',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          IosG2TextField(
                            controller: _reasonCtrl,
                            label: 'Mandatory Reversal Reason',
                            hintText:
                                'e.g., Duplicate UPI entry or cheque bounce',
                            prefixIcon: CupertinoIcons.doc_plaintext,
                            maxLines: 2,
                          ),
                          const SizedBox(height: 10),
                          IosG2TextField(
                            controller: _refCtrl,
                            label: 'Reference No. (Optional)',
                            hintText: 'Bank reversal / credit note ref',
                            prefixIcon: CupertinoIcons.number,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: IosG2Button(
                                  label: 'Cancel',
                                  variant: IosG2ButtonVariant.secondary,
                                  height: 44,
                                  onPressed: _isReversing
                                      ? null
                                      : () => setState(() {
                                          _showReverseForm = false;
                                          _localError = null;
                                        }),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: IosG2Button(
                                  label: 'Issue Credit Note',
                                  variant: IosG2ButtonVariant.destructive,
                                  height: 44,
                                  isLoading: _isReversing,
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
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final valColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 106,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: labelColor),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: valColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: ShapeDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.12),
        shape: SmoothRectangleBorder(
          borderRadius: AppShapes.chipBorderRadius,
        ),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
          color: color,
        ),
      ),
    );
  }
}
