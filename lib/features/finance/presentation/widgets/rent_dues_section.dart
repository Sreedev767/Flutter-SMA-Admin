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
    final c = context.designColors;
    final t = context.designText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Compact Summary Header
        Row(
          children: [
            Expanded(
              child: AppCard(
                padding: DesignSpacing.insetCard,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          CupertinoIcons.clock_fill,
                          size: 15,
                          color: c.statusDue.foreground,
                        ),
                        const SizedBox(width: DesignSpacing.s8),
                        Expanded(
                          child: Text(
                            'Pending Dues',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.caption.copyWith(
                              fontWeight: FontWeight.w600,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: DesignSpacing.s8),
                    AmountText(
                      amount: state.totalPendingRentAmount,
                      size: AmountTextSize.title,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: DesignSpacing.s12),
            Expanded(
              child: AppCard(
                padding: DesignSpacing.insetCard,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          CupertinoIcons.exclamationmark_triangle_fill,
                          size: 15,
                          color: c.statusOverdue.foreground,
                        ),
                        const SizedBox(width: DesignSpacing.s8),
                        Expanded(
                          child: Text(
                            'Overdue',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.caption.copyWith(
                              fontWeight: FontWeight.w600,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: DesignSpacing.s8),
                    Text(
                      '${state.overdueRentCount} of ${state.pendingRents.length}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.moneyTitle.copyWith(
                        color: state.overdueRentCount > 0
                            ? c.statusOverdue.foreground
                            : c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: DesignSpacing.s16),

        if (state.pendingRents.isEmpty)
          EmptyState(
            icon: CupertinoIcons.checkmark_seal_fill,
            title: 'All Rents Settled',
            message:
                'Zero pending or overdue rent invoices for ${state.propertyName}.',
          )
        else
          for (final due in state.pendingRents) ...[
            _PendingRentCard(item: due, propertyName: state.propertyName),
            const SizedBox(height: DesignSpacing.s12),
          ],
      ],
    );
  }
}

class _PendingRentCard extends StatelessWidget {
  final PendingRentItemDto item;
  final String propertyName;

  const _PendingRentCard({required this.item, required this.propertyName});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return AppCard(
      padding: DesignSpacing.insetCard,
      borderColor: item.isOverdue ? c.statusOverdue.border : null,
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
                      style: t.titleSmall.copyWith(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: DesignSpacing.s8),
                    Wrap(
                      spacing: DesignSpacing.s8,
                      runSpacing: DesignSpacing.s8,
                      children: [
                        _MiniChip(
                          icon: CupertinoIcons.bed_double_fill,
                          label: item.unitLabel,
                          token: c.info,
                        ),
                        if (item.isOverdue)
                          StatusChip(
                            status: DormInStatus.overdue,
                            icon: CupertinoIcons.exclamationmark_circle_fill,
                            label: '${item.daysOverdue}d overdue',
                            compact: true,
                          )
                        else if (item.dueDate != null)
                          StatusChip(
                            status: DormInStatus.due,
                            icon: CupertinoIcons.calendar,
                            label: 'Due ${item.formattedDueDate}',
                            compact: true,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: DesignSpacing.s12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AmountText(
                    amount: item.dueAmount,
                    size: AmountTextSize.title,
                    color: item.isOverdue
                        ? c.statusOverdue.foreground
                        : c.brandText,
                  ),
                  if (item.billingPeriod.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.billingPeriod,
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: DesignSpacing.s12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Remind',
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.compact,
                  leadingIcon: CupertinoIcons.chat_bubble_text_fill,
                  expand: true,
                  onPressed: () async {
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
              Flexible(
                fit: FlexFit.loose,
                child: PermissionGate(
                  menuKey: 'assets.payments',
                  action: PermissionActionType.create,
                  hideWhenLocked: true,
                  child: Padding(
                    padding: const EdgeInsets.only(left: DesignSpacing.s12),
                    child: AppButton(
                      label: 'Mark Paid',
                      size: AppButtonSize.compact,
                      leadingIcon: CupertinoIcons.checkmark_circle_fill,
                      expand: true,
                      onPressed: () {
                        showMarkPaidSheet(
                          context: context,
                          pendingRent: item,
                          propertyName: propertyName,
                        );
                      },
                    ),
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
  final DesignStatusToken token;

  const _MiniChip({
    required this.icon,
    required this.label,
    required this.token,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.designText;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignSpacing.s8,
        vertical: DesignSpacing.s4,
      ),
      decoration: DesignRadii.decoration(
        color: token.background,
        radius: DesignRadii.chip,
        borderColor: token.border,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: token.foreground),
          const SizedBox(width: DesignSpacing.s4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: token.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 1-Tap "Mark Paid" canonical [BottomSheetScaffold] (`AddPayment`) offering
/// instant Branded PDF Receipt & WhatsApp Share upon recording.
Future<void> showMarkPaidSheet({
  required BuildContext context,
  required PendingRentItemDto pendingRent,
  required String propertyName,
}) {
  return showDesignBottomSheet<void>(
    context: context,
    title: 'Collect Rent Payment',
    subtitle: '${pendingRent.tenantName} / ${pendingRent.unitLabel}',
    bodyBuilder: (_) => _MarkPaidSheetBody(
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
    final amountError = FormValidators.money(
      _amountCtrl.text,
      label: 'Payment amount',
      min: 0.01,
    );
    if (amountError != null) {
      setState(() => _error = 'Enter a valid payment amount greater than 0.');
      return;
    }
    final metaError = FormValidators.firstError([
      () => FormValidators.maxLength(
        _refCtrl.text,
        FormValidators.maxShortTextLength,
        label: 'Transaction reference',
      ),
      () => FormValidators.maxLength(
        _notesCtrl.text,
        FormValidators.maxNotesLength,
        label: 'Notes',
      ),
    ]);
    if (metaError != null) {
      setState(() => _error = metaError);
      return;
    }

    final amount = FormValidators.parseMoney(_amountCtrl.text)!;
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
    final c = context.designColors;
    final t = context.designText;

    if (_recordedResult != null) {
      final receipt = _recordedResult!.receiptItem;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppCard(
            borderColor: c.success.border,
            backgroundColor: c.success.background,
            padding: const EdgeInsets.all(DesignSpacing.s16),
            child: Column(
              children: [
                Icon(
                  CupertinoIcons.checkmark_seal_fill,
                  size: 42,
                  color: c.success.accent,
                ),
                const SizedBox(height: DesignSpacing.s12),
                Text(
                  'Payment Recorded',
                  style: t.title.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: DesignSpacing.s4),
                Text(
                  '${formatInr(receipt.amount)} received via ${receipt.paymentMode} (${receipt.receiptNumber})',
                  textAlign: TextAlign.center,
                  style: t.body.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignSpacing.s16),
          AppButton(
            label: 'Branded PDF Receipt',
            leadingIcon: CupertinoIcons.doc_text_fill,
            isLoading: _generatingPdf,
            expand: true,
            onPressed: () async {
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
          const SizedBox(height: DesignSpacing.s12),
          AppButton(
            label: 'Share Receipt on WhatsApp',
            variant: AppButtonVariant.secondary,
            leadingIcon: CupertinoIcons.chat_bubble_text_fill,
            expand: true,
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final launched = await WhatsAppFinanceHelper.sendPaymentReceipt(
                payment: receipt,
                propertyName: widget.propertyName,
                overridePhone: widget.pendingRent.tenantPhone,
              );
              if (!launched && context.mounted) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Receipt copied to clipboard for WhatsApp.'),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: DesignSpacing.s8),
          AppButton(
            label: 'Done',
            variant: AppButtonVariant.text,
            expand: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
    }

    final parsedAmt = FormValidators.parseMoney(_amountCtrl.text);
    final due = widget.pendingRent.dueAmount;
    final quickAmounts = <double>{
      if (due > 0) due,
      if (due > 2000) (due / 2).roundToDouble(),
      5000,
      10000,
    }.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppTextField(
          controller: _amountCtrl,
          label: 'Amount Received (INR)',
          hintText: '8500',
          prefixIcon: CupertinoIcons.money_dollar_circle,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
        ),
        if (quickAmounts.isNotEmpty) ...[
          const SizedBox(height: DesignSpacing.s8),
          AmountQuickChips(
            amounts: quickAmounts,
            selectedAmount: parsedAmt,
            scrollable: true,
            onSelected: (val) {
              setState(() {
                _amountCtrl.text = val.round().toString();
              });
            },
          ),
        ],
        const SizedBox(height: DesignSpacing.s12),
        ChipSelector<String>.single(
          label: 'Payment Mode',
          selected: _selectedMode,
          options: [
            for (final mode in FinancePaymentModes.all)
              ChipSelectorOption<String>(value: mode, label: mode),
          ],
          onChanged: (mode) => setState(() => _selectedMode = mode),
        ),
        const SizedBox(height: DesignSpacing.s12),
        AppTextField(
          controller: _refCtrl,
          label: 'UTR / Transaction Reference (Optional)',
          hintText: 'e.g., 421908231109',
          prefixIcon: CupertinoIcons.number,
          maxLength: FormValidators.maxShortTextLength,
        ),
        const SizedBox(height: DesignSpacing.s12),
        AppTextField(
          controller: _notesCtrl,
          label: 'Notes (Optional)',
          hintText: 'e.g., Full April rent paid via GPay',
          prefixIcon: CupertinoIcons.doc_text,
          maxLength: FormValidators.maxNotesLength,
        ),
        if (_error != null) ...[
          const SizedBox(height: DesignSpacing.s12),
          Container(
            padding: const EdgeInsets.all(DesignSpacing.s12),
            decoration: DesignRadii.decoration(
              color: c.danger.background,
              radius: DesignRadii.chip,
              borderColor: c.danger.border,
            ),
            child: Text(
              _error!,
              style: t.labelCompact.copyWith(color: c.danger.foreground),
            ),
          ),
        ],
        const SizedBox(height: DesignSpacing.s16),
        AppButton(
          label: 'Confirm Payment',
          leadingIcon: CupertinoIcons.checkmark_circle_fill,
          isLoading: _submitting,
          expand: true,
          onPressed: _submitting ? null : _submit,
        ),
      ],
    );
  }
}
