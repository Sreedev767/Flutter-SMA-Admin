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
import 'payment_detail_sheet.dart';

/// Section C of Unified Finance Hub:
/// Filterable Quick Expense Logger (`EB/Electricity`, `Water`, `Groceries/Mess`,
/// `Staff Salary`, `Repairs/Maintenance`, `Misc`) with `+ Add Expense` sheet
/// backed by `PrioritizedOfflineRequestQueue` when offline.
class ExpensesSection extends StatelessWidget {
  final FinanceState state;
  final ValueChanged<String> onCategorySelected;

  const ExpensesSection({
    super.key,
    required this.state,
    required this.onCategorySelected,
  });

  static IconData iconForCategory(String category) {
    return switch (category) {
      'EB/Electricity' => CupertinoIcons.bolt_fill,
      'Water' => CupertinoIcons.drop_fill,
      'Groceries/Mess' => CupertinoIcons.cart_fill,
      'Staff Salary' => CupertinoIcons.person_2_fill,
      'Repairs/Maintenance' => CupertinoIcons.wrench_fill,
      _ => CupertinoIcons.cube_box_fill,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final categories = ['All', ...FinanceExpenseCategories.all];
    final items = state.filteredExpenses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Expense Summary + Add CTA
        AppCard(
          padding: DesignSpacing.insetCard,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.selectedExpenseCategory == 'All'
                          ? 'Total Logged Expenses'
                          : state.selectedExpenseCategory,
                      style: t.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(height: DesignSpacing.s4),
                    AmountText(
                      amount: state.totalFilteredExpenses,
                      size: AmountTextSize.title,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: DesignSpacing.s12),
              PermissionGate(
                menuKey: 'assets.payments',
                action: PermissionActionType.create,
                hideWhenLocked: true,
                child: AppButton(
                  label: 'Add Expense',
                  leadingIcon: CupertinoIcons.add,
                  size: AppButtonSize.compact,
                  onPressed: () {
                    showAddExpenseSheet(context: context);
                  },
                ),
              ),
            ],
          ),
        ),

        if (state.queuedOfflineExpenses.isNotEmpty) ...[
          const SizedBox(height: DesignSpacing.s12),
          AppCard(
            borderColor: c.warning.border,
            backgroundColor: c.warning.background,
            padding: const EdgeInsets.symmetric(
              horizontal: DesignSpacing.s12,
              vertical: DesignSpacing.s12,
            ),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.cloud_upload_fill,
                  size: 18,
                  color: c.warning.foreground,
                ),
                const SizedBox(width: DesignSpacing.s12),
                Expanded(
                  child: Text(
                    '${state.queuedOfflineExpenses.length} offline expense'
                    '${state.queuedOfflineExpenses.length == 1 ? '' : 's'} '
                    'queued with Idempotency-Key. Pull to sync when online.',
                    style: t.labelCompact.copyWith(color: c.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: DesignSpacing.s12),

        // Category Filter Chips (`>= 48dp` targets)
        ChipSelector<String>.single(
          scrollable: true,
          selected: state.selectedExpenseCategory,
          options: [
            for (final cat in categories)
              ChipSelectorOption<String>(
                value: cat,
                label: cat,
                icon: cat == 'All' ? null : iconForCategory(cat),
              ),
          ],
          onChanged: onCategorySelected,
        ),

        const SizedBox(height: DesignSpacing.s12),

        if (items.isEmpty)
          EmptyState(
            icon: CupertinoIcons.tray,
            title: 'No expenses in ${state.selectedExpenseCategory}',
            message:
                'Tap Add Expense to log electricity, water, groceries, salaries, or repairs.',
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  _ExpenseRowTile(
                    item: items[i],
                    onTap: () {
                      HapticFeedback.lightImpact();
                      showPaymentDetailSheet(
                        context: context,
                        payment: items[i],
                        propertyName: state.propertyName,
                      );
                    },
                  ),
                  if (i < items.length - 1)
                    Divider(height: 1, indent: 64, color: c.divider),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _ExpenseRowTile extends StatelessWidget {
  final PaymentLedgerItemDto item;
  final VoidCallback onTap;

  const _ExpenseRowTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final iconBg = item.queuedOffline ? c.warning.background : c.brandContainer;
    final iconBorder = item.queuedOffline ? c.warning.border : c.brandBorder;
    final iconFg = item.queuedOffline ? c.warning.foreground : c.brandText;

    return Semantics(
      button: true,
      label:
          '${item.notes.isNotEmpty ? item.notes : item.category}, ${formatInr(item.amount)}',
      child: InkWell(
        onTap: onTap,
        hoverColor: c.interactiveHover,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: DesignSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignSpacing.s16,
              vertical: DesignSpacing.s12,
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: DesignRadii.decoration(
                    color: iconBg,
                    radius: DesignRadii.chip,
                    borderColor: iconBorder,
                  ),
                  child: Icon(
                    ExpensesSection.iconForCategory(item.category),
                    size: 19,
                    color: iconFg,
                  ),
                ),
                const SizedBox(width: DesignSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.notes.isNotEmpty ? item.notes : item.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyStrong.copyWith(color: c.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.category} / ${item.paymentMode} / ${item.formattedDate}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.caption.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: DesignSpacing.s12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '-${formatInr(item.amount)}',
                      style: t.moneyBody.copyWith(color: iconFg),
                    ),
                    const SizedBox(height: 2),
                    if (item.queuedOffline)
                      const StatusChip(
                        status: DormInStatus.due,
                        label: 'QUEUED OFFLINE',
                        compact: true,
                        showDot: false,
                      )
                    else
                      Text(
                        item.receiptNumber,
                        style: t.caption
                            .copyWith(
                              fontWeight: FontWeight.w600,
                              color: c.textSecondary,
                            )
                            .tabular,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// `+ Add Expense` canonical [BottomSheetScaffold] with offline queue support.
Future<void> showAddExpenseSheet({required BuildContext context}) {
  return showDesignBottomSheet<void>(
    context: context,
    title: 'Log Property Expense',
    subtitle: 'Saved online or safely queued offline with Idempotency-Key',
    bodyBuilder: (_) => const _AddExpenseSheetBody(),
  );
}

class _AddExpenseSheetBody extends ConsumerStatefulWidget {
  const _AddExpenseSheetBody();

  @override
  ConsumerState<_AddExpenseSheetBody> createState() =>
      _AddExpenseSheetBodyState();
}

class _AddExpenseSheetBodyState extends ConsumerState<_AddExpenseSheetBody> {
  String _selectedCategory = FinanceExpenseCategories.all.first;
  String _selectedMode = 'UPI';
  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  final TextEditingController _vendorCtrl = TextEditingController();
  final TextEditingController _refCtrl = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    _vendorCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amountError = FormValidators.money(
      _amountCtrl.text,
      label: 'Expense amount',
      min: 0.01,
    );
    if (amountError != null) {
      setState(() => _error = 'Please enter a valid expense amount.');
      return;
    }
    if (_descCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please enter a brief expense description.');
      return;
    }
    final textError = FormValidators.firstError([
      () => FormValidators.maxLength(
        _descCtrl.text,
        FormValidators.maxNotesLength,
        label: 'Description',
      ),
      () => FormValidators.maxLength(
        _vendorCtrl.text,
        FormValidators.maxNameLength,
        label: 'Vendor',
      ),
      () => FormValidators.maxLength(
        _refCtrl.text,
        FormValidators.maxShortTextLength,
        label: 'Reference',
      ),
    ]);
    if (textError != null) {
      setState(() => _error = textError);
      return;
    }

    final amount = FormValidators.parseMoney(_amountCtrl.text)!;
    HapticFeedback.mediumImpact();
    setState(() {
      _submitting = true;
      _error = null;
    });

    final propertyId = ref.read(financeNotifierProvider).propertyId;
    final res = await ref
        .read(financeNotifierProvider.notifier)
        .logExpense(
          LogExpensePayload(
            propertyId: propertyId,
            category: _selectedCategory,
            amount: amount,
            paymentMode: _selectedMode,
            description: _descCtrl.text.trim(),
            vendorName: _vendorCtrl.text.trim().isEmpty
                ? null
                : _vendorCtrl.text.trim(),
            referenceNo: _refCtrl.text.trim().isEmpty
                ? null
                : _refCtrl.text.trim(),
            expenseDate: DateTime.now(),
          ),
        );

    if (!mounted) return;
    if (res != null) {
      HapticFeedback.lightImpact();
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(res.message)));
    } else {
      final err = ref.read(financeNotifierProvider).errorMessage;
      setState(() {
        _submitting = false;
        _error = err ?? 'Could not save expense.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final parsedAmt = FormValidators.parseMoney(_amountCtrl.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ChipSelector<String>.single(
          label: 'Expense Category',
          selected: _selectedCategory,
          options: [
            for (final cat in FinanceExpenseCategories.all)
              ChipSelectorOption<String>(
                value: cat,
                label: cat,
                icon: ExpensesSection.iconForCategory(cat),
              ),
          ],
          onChanged: (cat) => setState(() => _selectedCategory = cat),
        ),
        const SizedBox(height: DesignSpacing.s16),
        AppTextField(
          controller: _amountCtrl,
          label: 'Amount (INR)',
          hintText: '2400',
          prefixIcon: CupertinoIcons.money_dollar_circle,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: DesignSpacing.s8),
        AmountQuickChips(
          amounts: const [500, 1000, 2500, 5000],
          selectedAmount: parsedAmt,
          scrollable: true,
          onSelected: (val) {
            setState(() {
              _amountCtrl.text = val.round().toString();
            });
          },
        ),
        const SizedBox(height: DesignSpacing.s12),
        AppTextField(
          controller: _descCtrl,
          label: 'Description',
          hintText: 'e.g., BESCOM EB bill - Block A',
          prefixIcon: CupertinoIcons.doc_text,
          maxLength: FormValidators.maxNotesLength,
        ),
        const SizedBox(height: DesignSpacing.s12),
        ChipSelector<String>.single(
          label: 'Paid Via',
          selected: _selectedMode,
          options: [
            for (final mode in FinancePaymentModes.all)
              ChipSelectorOption<String>(value: mode, label: mode),
          ],
          onChanged: (mode) => setState(() => _selectedMode = mode),
        ),
        const SizedBox(height: DesignSpacing.s12),
        AppTextField(
          controller: _vendorCtrl,
          label: 'Vendor / Payee (Optional)',
          hintText: 'e.g., Sri Lakshmi Water Tankers',
          prefixIcon: CupertinoIcons.building_2_fill,
          maxLength: FormValidators.maxNameLength,
        ),
        const SizedBox(height: DesignSpacing.s12),
        AppTextField(
          controller: _refCtrl,
          label: 'Bill / Reference No. (Optional)',
          hintText: 'e.g., INV-8821',
          prefixIcon: CupertinoIcons.number,
          maxLength: FormValidators.maxShortTextLength,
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
          label: 'Save Expense',
          leadingIcon: CupertinoIcons.checkmark_circle_fill,
          isLoading: _submitting,
          expand: true,
          onPressed: _submitting ? null : _submit,
        ),
      ],
    );
  }
}
