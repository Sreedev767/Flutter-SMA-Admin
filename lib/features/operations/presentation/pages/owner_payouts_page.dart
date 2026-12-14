import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/safe_navigation.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/operations_notifier.dart';
import '../../domain/operations_models.dart';

/// Owner-Only Nodal Split Payments, Linked Account Onboarding & Refund Reversal Hub (PDF §§4, 8).
/// Strictly hidden from Staff roles (enforced by router guard + backend [PropertyAccess(OwnerOnly = true)]).
class OwnerPayoutsPage extends ConsumerStatefulWidget {
  const OwnerPayoutsPage({super.key});

  @override
  ConsumerState<OwnerPayoutsPage> createState() => _OwnerPayoutsPageState();
}

class _OwnerPayoutsPageState extends ConsumerState<OwnerPayoutsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final propertyId = ref.read(activePropertyIdProvider) ?? 0;
      if (propertyId > 0) {
        ref.read(operationsNotifierProvider.notifier).loadOwnerPayouts(propertyId);
      }
    });
  }

  void _openLinkAccountDialog(
    BuildContext context,
    int propertyId,
    HostLinkedAccountModel current,
  ) {
    showDialog<void>(
      context: context,
      builder: (_) => _LinkAccountDialog(
        current: current,
        onSave: (linkedAccountId, commissionPercent) => ref
            .read(operationsNotifierProvider.notifier)
            .saveLinkedAccount(
              propertyId: propertyId,
              linkedAccountId: linkedAccountId,
              commissionPercent: commissionPercent,
            ),
      ),
    );
  }

  void _openRefundDialog(
    BuildContext context,
    int propertyId,
    SplitSettlementItem item,
  ) {
    showDialog<void>(
      context: context,
      builder: (_) => _RefundSplitOrderDialog(
        item: item,
        onConfirm: (reason) async {
          final ok = await ref
              .read(operationsNotifierProvider.notifier)
              .refundSplitOrder(
                propertyId: propertyId,
                paymentOrderId: item.paymentOrderId,
                reason: reason,
              );
          if (mounted) {
            ScaffoldMessenger.of(this.context).showSnackBar(
              SnackBar(
                content: Text(
                  ok
                      ? 'Refund & transfer reversal initiated.'
                      : 'Unable to initiate refund right now.',
                ),
              ),
            );
          }
          return ok;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOwner = ref.watch(permissionsProvider).valueOrNull?.isOwner ?? false;
    final state = ref.watch(operationsNotifierProvider);
    final activePropertyId = ref.watch(activePropertyIdProvider) ?? 0;
    final activeProperty = ref.watch(activePropertyProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightBackground;
    final surfaceColor =
        isDark ? AppTheme.cardDarkBackground : AppTheme.cardLightBackground;
    final textPrimary =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final textSecondary =
        isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight;
    final dividerColor =
        isDark ? AppTheme.hairlineDividerDark : AppTheme.hairlineDividerLight;

    final totalGross = state.settlements.fold<double>(0, (s, e) => s + e.grossAmount);
    final totalCommission =
        state.settlements.fold<double>(0, (s, e) => s + e.platformCommission);
    final totalOwnerNet =
        state.settlements.fold<double>(0, (s, e) => s + e.ownerNetAmount);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.primaryColor,
          onRefresh: () async {
            if (activePropertyId > 0) {
              await ref
                  .read(operationsNotifierProvider.notifier)
                  .loadOwnerPayouts(activePropertyId);
            }
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 108),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (context.safeCanPop())
                          IconButton(
                            onPressed: () =>
                                context.safePop(fallbackRoute: '/operations'),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                            icon: Icon(
                              CupertinoIcons.chevron_back,
                              color: textPrimary,
                              size: 22,
                            ),
                          ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Owner Payouts & Splits',
                                style: AppPageLayout.pageTitle(context),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                activeProperty?.propertyName ?? 'Nodal Escrow Split Ledger',
                                style: TextStyle(fontSize: 13.5, color: textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (!ComplianceAndTierGuard.canAccessOwnerPayouts(isOwner: isOwner))
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: dividerColor),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              CupertinoIcons.lock_shield_fill,
                              size: 32,
                              color: AppColors.appleRed,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Owner-Only Financial Access',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Payout accounts, commission splits, and refund reversals are restricted strictly to Property Owners.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 13, color: textSecondary),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      // 1. Linked Payout Account Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: dividerColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Razorpay Route Linked Account',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: state.linkedAccount.isLinked
                                        ? AppColors.appleGreen.withValues(alpha: 0.14)
                                        : AppColors.appleOrange.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    state.linkedAccount.isLinked
                                        ? state.linkedAccount.onboardingStatus
                                        : 'NOT LINKED',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: state.linkedAccount.isLinked
                                          ? AppColors.appleGreen
                                          : AppColors.appleOrange,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              state.linkedAccount.isLinked
                                  ? 'Account ID: ${state.linkedAccount.linkedAccountId} · Commission: ${state.linkedAccount.commissionPercent.toStringAsFixed(1)}%'
                                  : 'Link your RBI-regulated nodal payout account so rent splits directly to your bank.',
                              style: TextStyle(fontSize: 13, color: textSecondary),
                            ),
                            const SizedBox(height: 12),
                            CupertinoButton(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              color: AppTheme.primaryColor,
                              borderRadius: BorderRadius.circular(10),
                              onPressed: activePropertyId > 0
                                  ? () => _openLinkAccountDialog(
                                        context,
                                        activePropertyId,
                                        state.linkedAccount,
                                      )
                                  : null,
                              child: Text(
                                state.linkedAccount.isLinked
                                    ? 'Update Linked Account'
                                    : 'Link Payout Account',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 2. Nodal Split Metrics Summary
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: dividerColor),
                        ),
                        child: Row(
                          children: [
                            _PayoutStat(
                              label: 'Gross Collected',
                              value: '₹${totalGross.toStringAsFixed(0)}',
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                            ),
                            _PayoutStat(
                              label: 'Platform Fee',
                              value: '₹${totalCommission.toStringAsFixed(0)}',
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                            ),
                            _PayoutStat(
                              label: 'Owner Net',
                              value: '₹${totalOwnerNet.toStringAsFixed(0)}',
                              textPrimary: AppColors.appleGreen,
                              textSecondary: textSecondary,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      Text(
                        'Split Settlement Ledger',
                        style: AppPageLayout.sectionTitle(context),
                      ),
                      const SizedBox(height: 10),

                      if (state.isLoading && state.settlements.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 36),
                          child: Center(child: CupertinoActivityIndicator()),
                        )
                      else if (state.settlements.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: surfaceColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: dividerColor),
                          ),
                          child: Column(
                            children: [
                              Icon(CupertinoIcons.money_dollar_circle, size: 30, color: textSecondary),
                              const SizedBox(height: 8),
                              Text(
                                'No split settlements recorded yet',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Verified HMAC-signed rent and booking settlements appear here automatically with transfer status and refund controls.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12.5, color: textSecondary),
                              ),
                            ],
                          ),
                        )
                      else
                        ...state.settlements.map((item) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: dividerColor),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.gatewayOrderId.isNotEmpty
                                            ? item.gatewayOrderId
                                            : 'Order #${item.paymentOrderId}',
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: textPrimary,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${item.orderStatus} · ${item.transferStatus}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: item.orderStatus.toUpperCase() == 'CAPTURED'
                                            ? AppColors.appleGreen
                                            : AppTheme.primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Gross ₹${item.grossAmount.toStringAsFixed(0)} · Tax ₹${item.taxAmount.toStringAsFixed(0)} · Fee ₹${item.platformCommission.toStringAsFixed(0)} · Net ₹${item.ownerNetAmount.toStringAsFixed(0)}',
                                  style: TextStyle(fontSize: 12.5, color: textSecondary),
                                ),
                                if (item.canRefund) ...[
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: CupertinoButton(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      color: AppColors.appleRed.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                      onPressed: () => _openRefundDialog(
                                        context,
                                        activePropertyId,
                                        item,
                                      ),
                                      child: const Text(
                                        'Refund & Reverse',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.appleRed,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PayoutStat extends StatelessWidget {
  final String label;
  final String value;
  final Color textPrimary;
  final Color textSecondary;

  const _PayoutStat({
    required this.label,
    required this.value,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11.5, color: textSecondary)),
        ],
      ),
    );
  }
}

class _LinkAccountDialog extends StatefulWidget {
  final HostLinkedAccountModel current;
  final Future<void> Function(String linkedAccountId, double commissionPercent)
  onSave;

  const _LinkAccountDialog({required this.current, required this.onSave});

  @override
  State<_LinkAccountDialog> createState() => _LinkAccountDialogState();
}

class _LinkAccountDialogState extends State<_LinkAccountDialog> {
  late final TextEditingController _accCtrl;
  late final TextEditingController _commCtrl;

  @override
  void initState() {
    super.initState();
    _accCtrl = TextEditingController(
      text: widget.current.linkedAccountId.isNotEmpty
          ? widget.current.linkedAccountId
          : 'acc_dormin_host_01',
    );
    _commCtrl = TextEditingController(
      text: widget.current.commissionPercent.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _accCtrl.dispose();
    _commCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      title: const Text('Razorpay Route Linked Account'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Only your aggregator LinkedAccountId and status are stored. DormIn never holds pass-through rent.',
            style: TextStyle(fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _accCtrl,
            decoration: const InputDecoration(
              labelText: 'Linked Account ID',
              hintText: 'acc_XXXXXXXXXXXXXX',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _commCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Platform Commission (%)',
              hintText: '5.0',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            final id = _accCtrl.text.trim();
            if (id.isEmpty) return;
            final comm = double.tryParse(_commCtrl.text.trim());
            if (comm == null || comm.isNaN || comm < 0 || comm > 25.0) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Commission must be a number between 0 and 25.'),
                ),
              );
              return;
            }
            if (!RegExp(r'^[A-Za-z0-9_]{6,64}$').hasMatch(id)) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Linked Account ID may contain only letters, digits and underscores (6-64 chars).',
                  ),
                ),
              );
              return;
            }
            await widget.onSave(id, comm);
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Save Account'),
        ),
      ],
    );
  }
}

class _RefundSplitOrderDialog extends StatefulWidget {
  final SplitSettlementItem item;
  final Future<bool> Function(String reason) onConfirm;

  const _RefundSplitOrderDialog({required this.item, required this.onConfirm});

  @override
  State<_RefundSplitOrderDialog> createState() =>
      _RefundSplitOrderDialogState();
}

class _RefundSplitOrderDialogState extends State<_RefundSplitOrderDialog> {
  final TextEditingController _reasonCtrl = TextEditingController(
    text: 'Cancellation as per property policy',
  );

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      title: const Text('Initiate Refund & Reversal'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order ${widget.item.gatewayOrderId} · Gross ₹${widget.item.grossAmount.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          const Text(
            'This reverses the split transfer from your linked account and dispatches a Tier-1 refund alert to the occupant.',
            style: TextStyle(fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reasonCtrl,
            decoration: const InputDecoration(labelText: 'Refund Reason'),
            maxLines: 2,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.appleRed,
            foregroundColor: Colors.white,
          ),
          onPressed: () async {
            final reason = _reasonCtrl.text.trim().isEmpty
                ? 'Owner initiated refund'
                : _reasonCtrl.text.trim();
            await widget.onConfirm(reason);
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Confirm Refund'),
        ),
      ],
    );
  }
}
