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
import '../../application/finance_state.dart';
import '../../infrastructure/dtos/finance_dtos.dart';
import '../../infrastructure/services/finance_pdf_service.dart';

/// Section B of Unified Finance Hub:
/// Live Pending & Overdue tenant rents with Room/Bed badges, overdue pills,
/// 1-Tap WhatsApp Rent Reminder (`url_launcher`), and 1-Tap "Mark Paid" Sheet.
class RentDuesSection extends StatelessWidget {
  final FinanceState state;

  const RentDuesSection({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Compact Summary Header
        Row(
          children: [
            Expanded(
              child: IosG2Card(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          CupertinoIcons.clock_fill,
                          size: 15,
                          color: AppColors.appleOrange,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Pending Dues',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatInr(state.totalPendingRentAmount),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: IosG2Card(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          CupertinoIcons.exclamationmark_triangle_fill,
                          size: 15,
                          color: AppColors.appleRed,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Overdue',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${state.overdueRentCount} of ${state.pendingRents.length}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                        color: state.overdueRentCount > 0
                            ? AppColors.appleRed
                            : textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        if (state.pendingRents.isEmpty)
          IosG2Card(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
            child: Column(
              children: [
                const Icon(
                  CupertinoIcons.checkmark_seal_fill,
                  size: 40,
                  color: AppColors.appleGreen,
                ),
                const SizedBox(height: 10),
                Text(
                  'All Rents Settled',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Zero pending or overdue rent invoices for ${state.propertyName}.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: textSecondary),
                ),
              ],
            ),
          )
        else
          for (final due in state.pendingRents) ...[
            _PendingRentCard(
              item: due,
              propertyName: state.propertyName,
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _PendingRentCard extends StatelessWidget {
  final PendingRentItemDto item;
  final String propertyName;

  const _PendingRentCard({
    required this.item,
    required this.propertyName,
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

    return IosG2Card(
      padding: const EdgeInsets.all(16),
      borderColor: item.isOverdue
          ? AppColors.appleRed.withValues(alpha: 0.35)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.tenantName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _MiniChip(
                          icon: CupertinoIcons.bed_double_fill,
                          label: item.unitLabel,
                          color: AppColors.appleBlue,
                        ),
                        if (item.isOverdue)
                          _MiniChip(
                            icon: CupertinoIcons.exclamationmark_circle_fill,
                            label: '${item.daysOverdue}d overdue',
                            color: AppColors.appleRed,
                          )
                        else if (item.dueDate != null)
                          _MiniChip(
                            icon: CupertinoIcons.calendar,
                            label: 'Due ${item.formattedDueDate}',
                            color: AppColors.appleOrange,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatInr(item.dueAmount),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: item.isOverdue
                          ? AppColors.appleRed
                          : AppColors.brandRose,
                    ),
                  ),
                  if (item.billingPeriod.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.billingPeriod,
                      style: TextStyle(fontSize: 11.5, color: textSecondary),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: IosG2Button(
                  label: 'Remind',
                  variant: IosG2ButtonVariant.secondary,
                  leadingIcon: CupertinoIcons.chat_bubble_text_fill,
                  height: 42,
                  onPressed: () async {
                    HapticFeedback.lightImpact();
                    final messenger = ScaffoldMessenger.of(context);
                    final launched =
                        await WhatsAppFinanceHelper.sendRentReminder(
                          item: item,
                          propertyName: propertyName,
                        );
                    if (!launched && context.mounted) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            'WhatsApp reminder copied to clipboard.',
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
              PermissionGate(
                menuKey: 'assets.payments',
                action: PermissionActionType.create,
                hideWhenLocked: true,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: IosG2Button(
                    label: 'Mark Paid',
                    leadingIcon: CupertinoIcons.checkmark_circle_fill,
                    expand: false,
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      showMarkPaidSheet(
                        context: context,
                        pendingRent: item,
                        propertyName: propertyName,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MiniChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: ShapeDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.11),
        shape: SmoothRectangleBorder(borderRadius: AppShapes.chipBorderRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// 1-Tap "Mark Paid" Apple HIG G2 bottom sheet (`AddPayment`) offering instant
/// Branded PDF Receipt & WhatsApp Share upon recording.
Future<void> showMarkPaidSheet({
  required BuildContext context,
  required PendingRentItemDto pendingRent,
  required String propertyName,
}) {
  return showIosG2BottomSheet<void>(
    context: context,
    title: 'Collect Rent Payment',
    subtitle: '${pendingRent.tenantName} / ${pendingRent.unitLabel}',
    builder: (_) => _MarkPaidSheetBody(
      pendingRent: pendingRent,
      propertyName: propertyName,
    ),
  );
}

class _MarkPaidSheetBody extends ConsumerStatefulWidget {
  final PendingRentItemDto pendingRent;
  final String propertyName;

  const _MarkPaidSheetBody({
    required this.pendingRent,
    required this.propertyName,
  });

  @override
  ConsumerState<_MarkPaidSheetBody> createState() => _MarkPaidSheetBodyState();
}

class _MarkPaidSheetBodyState extends ConsumerState<_MarkPaidSheetBody> {
  late final TextEditingController _amountCtrl;
  final TextEditingController _refCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();
  String _selectedMode = 'UPI';
  bool _submitting = false;
  bool _generatingPdf = false;
  String? _error;
  FinanceWriteResult? _recordedResult;

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController(
      text: widget.pendingRent.dueAmount.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amountCtrl.text.trim().replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Enter a valid payment amount greater than 0.');
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _submitting = true;
      _error = null;
    });

    final propertyId = widget.pendingRent.propertyId > 0
        ? widget.pendingRent.propertyId
        : ref.read(financeNotifierProvider).propertyId;

    final result = await ref
        .read(financeNotifierProvider.notifier)
        .recordRentPayment(
          RecordRentPaymentPayload(
            propertyId: propertyId,
            bookingId: widget.pendingRent.bookingId > 0
                ? widget.pendingRent.bookingId
                : null,
            pendingPaymentId: widget.pendingRent.paymentId > 0
                ? widget.pendingRent.paymentId
                : null,
            tenantName: widget.pendingRent.tenantName,
            tenantPhone: widget.pendingRent.tenantPhone,
            roomNumber: widget.pendingRent.roomNumber,
            bedNumber: widget.pendingRent.bedNumber,
            amount: amount,
            paymentMode: _selectedMode,
            transactionRef: _refCtrl.text.trim().isEmpty
                ? null
                : _refCtrl.text.trim(),
            notes: _notesCtrl.text.trim().isEmpty
                ? null
                : _notesCtrl.text.trim(),
            paymentDate: DateTime.now(),
          ),
        );

    if (!mounted) return;
    if (result != null) {
      HapticFeedback.lightImpact();
      setState(() {
        _submitting = false;
        _recordedResult = result;
      });
    } else {
      final err = ref.read(financeNotifierProvider).errorMessage;
      setState(() {
        _submitting = false;
        _error = err ?? 'Unable to record rent payment.';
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

    if (_recordedResult != null) {
      final receipt = _recordedResult!.receiptItem;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          IosG2Card(
            borderColor: AppColors.appleGreen.withValues(alpha: 0.4),
            backgroundColor: AppColors.appleGreen.withValues(
              alpha: isDark ? 0.16 : 0.08,
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const Icon(
                  CupertinoIcons.checkmark_seal_fill,
                  size: 42,
                  color: AppColors.appleGreen,
                ),
                const SizedBox(height: 10),
                Text(
                  'Payment Recorded',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatInr(receipt.amount)} received via ${receipt.paymentMode} (${receipt.receiptNumber})',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13.5, color: textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          IosG2Button(
            label: 'Branded PDF Receipt',
            leadingIcon: CupertinoIcons.doc_text_fill,
            isLoading: _generatingPdf,
            onPressed: () async {
              HapticFeedback.lightImpact();
              setState(() => _generatingPdf = true);
              try {
                final bytes = await FinancePdfService.buildPaymentReceiptPdf(
                  propertyName: widget.propertyName,
                  payment: receipt,
                );
                await FinancePdfService.previewOrPrintPdf(
                  bytes: bytes,
                  name: '${receipt.receiptNumber}.pdf',
                );
              } finally {
                if (mounted) setState(() => _generatingPdf = false);
              }
            },
          ),
          const SizedBox(height: 10),
          IosG2Button(
            label: 'Share Receipt on WhatsApp',
            variant: IosG2ButtonVariant.secondary,
            leadingIcon: CupertinoIcons.chat_bubble_text_fill,
            onPressed: () async {
              HapticFeedback.lightImpact();
              final messenger = ScaffoldMessenger.of(context);
              final launched = await WhatsAppFinanceHelper.sendPaymentReceipt(
                payment: receipt,
                propertyName: widget.propertyName,
                overridePhone: widget.pendingRent.tenantPhone,
              );
              if (!launched && context.mounted) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Receipt copied to clipboard for WhatsApp.',
                    ),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 10),
          IosG2Button(
            label: 'Done',
            variant: IosG2ButtonVariant.ghost,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          IosG2TextField(
            controller: _amountCtrl,
            label: 'Amount Received (INR)',
            hintText: '8500',
            prefixIcon: CupertinoIcons.money_dollar_circle,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 14),
          Text(
            'Payment Mode',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mode in FinancePaymentModes.all)
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedMode = mode);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: ShapeDecoration(
                      color: _selectedMode == mode
                          ? AppColors.brandRose
                          : (isDark
                                ? AppColors.darkElevatedSurface
                                : AppColors.lightBackground),
                      shape: SmoothRectangleBorder(
                        borderRadius: AppShapes.chipBorderRadius,
                        side: BorderSide(
                          color: _selectedMode == mode
                              ? AppColors.brandRose
                              : (isDark
                                    ? AppColors.darkSeparator
                                    : AppColors.lightGroupedSeparator),
                        ),
                      ),
                    ),
                    child: Text(
                      mode,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _selectedMode == mode
                            ? Colors.white
                            : textPrimary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          IosG2TextField(
            controller: _refCtrl,
            label: 'UTR / Transaction Reference (Optional)',
            hintText: 'e.g., 421908231109',
            prefixIcon: CupertinoIcons.number,
          ),
          const SizedBox(height: 12),
          IosG2TextField(
            controller: _notesCtrl,
            label: 'Notes (Optional)',
            hintText: 'e.g., Full April rent paid via GPay',
            prefixIcon: CupertinoIcons.doc_text,
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.appleRed,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 18),
          IosG2Button(
            label: 'Confirm Payment',
            leadingIcon: CupertinoIcons.checkmark_circle_fill,
            isLoading: _submitting,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
