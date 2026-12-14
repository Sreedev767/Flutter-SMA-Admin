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
import 'payment_detail_sheet.dart';

/// Section C of Unified Finance Hub:
/// Filterable Quick Expense Logger (`EB/Electricity`, `Water`, `Groceries/Mess`,
/// `Staff Salary`, `Repairs/Maintenance`, `Misc`) with `+ Add Expense` G2 sheet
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final categories = ['All', ...FinanceExpenseCategories.all];
    final items = state.filteredExpenses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Expense Summary + Add CTA
        IosG2Card(
          padding: const EdgeInsets.all(16),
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
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatInr(state.totalFilteredExpenses),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              PermissionGate(
                menuKey: 'assets.payments',
                action: PermissionActionType.create,
                hideWhenLocked: true,
                child: IosG2Button(
                  label: 'Add Expense',
                  leadingIcon: CupertinoIcons.add,
                  expand: false,
                  height: 42,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    showAddExpenseSheet(context: context);
                  },
                ),
              ),
            ],
          ),
        ),

        if (state.queuedOfflineExpenses.isNotEmpty) ...[
          const SizedBox(height: 10),
          IosG2Card(
            borderColor: AppColors.appleOrange.withValues(alpha: 0.45),
            backgroundColor: AppColors.appleOrange.withValues(
              alpha: isDark ? 0.16 : 0.08,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                const Icon(
                  CupertinoIcons.cloud_upload_fill,
                  size: 18,
                  color: AppColors.appleOrange,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${state.queuedOfflineExpenses.length} offline expense'
                    '${state.queuedOfflineExpenses.length == 1 ? '' : 's'} '
                    'queued with Idempotency-Key. Pull to sync when online.',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 14),

        // Category Filter Chips
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final cat = categories[idx];
              final selected = state.selectedExpenseCategory == cat;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onCategorySelected(cat);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: ShapeDecoration(
                    color: selected
                        ? AppColors.brandRose
                        : (isDark
                              ? AppColors.darkSurface
                              : AppColors.lightSurface),
                    shape: SmoothRectangleBorder(
                      borderRadius: AppShapes.chipBorderRadius,
                      side: BorderSide(
                        color: selected
                            ? AppColors.brandRose
                            : (isDark
                                  ? AppColors.darkSeparator
                                  : AppColors.lightGroupedSeparator),
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (cat != 'All') ...[
                        Icon(
                          iconForCategory(cat),
                          size: 13,
                          color: selected ? Colors.white : textSecondary,
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        cat,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 14),

        if (items.isEmpty)
          IosG2Card(
            padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
            child: Column(
              children: [
                Icon(
                  CupertinoIcons.tray,
                  size: 36,
                  color: textSecondary.withValues(alpha: 0.7),
                ),
                const SizedBox(height: 10),
                Text(
                  'No expenses in ${state.selectedExpenseCategory}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap Add Expense to log electricity, water, groceries, salaries, or repairs.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: textSecondary),
                ),
              ],
            ),
          )
        else
          IosG2Card(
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
                    Divider(
                      height: 1,
                      indent: 64,
                      color: isDark
                          ? AppColors.darkSeparator
                          : AppColors.lightGroupedSeparator,
                    ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final accent = item.queuedOffline
        ? AppColors.appleOrange
        : AppColors.brandRose;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: ShapeDecoration(
                color: accent.withValues(alpha: isDark ? 0.2 : 0.11),
                shape: SmoothRectangleBorder(
                  borderRadius: AppShapes.chipBorderRadius,
                ),
              ),
              child: Icon(
                ExpensesSection.iconForCategory(item.category),
                size: 19,
                color: accent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.notes.isNotEmpty ? item.notes : item.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.category} / ${item.paymentMode} / ${item.formattedDate}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, color: textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '-${formatInr(item.amount)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.queuedOffline ? 'QUEUED OFFLINE' : item.receiptNumber,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: item.queuedOffline
                        ? AppColors.appleOrange
                        : textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// `+ Add Expense` Apple HIG G2 bottom sheet with offline queue support.
Future<void> showAddExpenseSheet({required BuildContext context}) {
  return showIosG2BottomSheet<void>(
    context: context,
    title: 'Log Property Expense',
    subtitle: 'Saved online or safely queued offline with Idempotency-Key',
    builder: (_) => const _AddExpenseSheetBody(),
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
    final amount = double.tryParse(_amountCtrl.text.trim().replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Please enter a valid expense amount.');
      return;
    }
    if (_descCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please enter a brief expense description.');
      return;
    }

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Expense Category',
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
              for (final cat in FinanceExpenseCategories.all)
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedCategory = cat);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: ShapeDecoration(
                      color: _selectedCategory == cat
                          ? AppColors.brandRose
                          : (isDark
                                ? AppColors.darkElevatedSurface
                                : AppColors.lightBackground),
                      shape: SmoothRectangleBorder(
                        borderRadius: AppShapes.chipBorderRadius,
                        side: BorderSide(
                          color: _selectedCategory == cat
                              ? AppColors.brandRose
                              : (isDark
                                    ? AppColors.darkSeparator
                                    : AppColors.lightGroupedSeparator),
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          ExpensesSection.iconForCategory(cat),
                          size: 13,
                          color: _selectedCategory == cat
                              ? Colors.white
                              : textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          cat,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: _selectedCategory == cat
                                ? Colors.white
                                : textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          IosG2TextField(
            controller: _amountCtrl,
            label: 'Amount (INR)',
            hintText: '2400',
            prefixIcon: CupertinoIcons.money_dollar_circle,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 12),
          IosG2TextField(
            controller: _descCtrl,
            label: 'Description',
            hintText: 'e.g., BESCOM EB bill - Block A',
            prefixIcon: CupertinoIcons.doc_text,
          ),
          const SizedBox(height: 12),
          Text(
            'Paid Via',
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
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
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
                        fontSize: 12.5,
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
          const SizedBox(height: 12),
          IosG2TextField(
            controller: _vendorCtrl,
            label: 'Vendor / Payee (Optional)',
            hintText: 'e.g., Sri Lakshmi Water Tankers',
            prefixIcon: CupertinoIcons.building_2_fill,
          ),
          const SizedBox(height: 12),
          IosG2TextField(
            controller: _refCtrl,
            label: 'Bill / Reference No. (Optional)',
            hintText: 'e.g., INV-8821',
            prefixIcon: CupertinoIcons.number,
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
            label: 'Save Expense',
            leadingIcon: CupertinoIcons.checkmark_circle_fill,
            isLoading: _submitting,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
