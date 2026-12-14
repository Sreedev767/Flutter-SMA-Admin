import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design_system/components/inputs/app_search_bar.dart';
import '../../../../core/design_system/layouts/page_header.dart';
import '../../../../core/design_system/layouts/page_scaffold.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../dashboard/application/dashboard_notifier.dart';
import '../../application/providers/staff_providers.dart';
import '../../domain/entities/staff_member.dart';
import '../widgets/salary_card.dart';

bool _isAddSalarySheetOpen = false;

/// Opens the bottom-sliding salary disbursement sheet for [staff] above the
/// root navigator (covering the persistent floating bottom navigation bar).
Future<void> showAddStaffSalarySheet({
  required BuildContext context,
  required WidgetRef ref,
  required StaffMember staff,
}) async {
  if (_isAddSalarySheetOpen) return;
  _isAddSalarySheetOpen = true;

  try {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddStaffSalarySheet(staff: staff),
    );
  } finally {
    _isAddSalarySheetOpen = false;
  }
}

/// Forwarded alias to [showAddStaffSalarySheet] for backward compatibility.
Future<void> showAddStaffSalaryDialog({
  required BuildContext context,
  required WidgetRef ref,
  required StaffMember staff,
}) {
  return showAddStaffSalarySheet(context: context, ref: ref, staff: staff);
}

class _AddStaffSalarySheet extends ConsumerStatefulWidget {
  final StaffMember staff;

  const _AddStaffSalarySheet({required this.staff});

  @override
  ConsumerState<_AddStaffSalarySheet> createState() =>
      _AddStaffSalarySheetState();
}

class _AddStaffSalarySheetState extends ConsumerState<_AddStaffSalarySheet> {
  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<int> _years = [2024, 2025, 2026, 2027];

  late final TextEditingController _amountController;
  late int _selectedMonth;
  late int _selectedYear;
  String? _localValidationError;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    final now = DateTime.now();
    final currentState = ref.read(
      staffSalaryNotifierProvider(widget.staff.staffId),
    );
    _selectedMonth =
        (currentState.selectedMonth >= 1 && currentState.selectedMonth <= 12)
        ? currentState.selectedMonth
        : now.month;
    _selectedYear = _years.contains(currentState.selectedYear)
        ? currentState.selectedYear
        : (_years.contains(now.year) ? now.year : 2026);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submitSalary() async {
    if (_isSubmitting) return;

    final rawAmount = _amountController.text.trim();
    final parsedAmount = double.tryParse(rawAmount);

    if (rawAmount.isEmpty || parsedAmount == null || parsedAmount <= 0) {
      setState(() {
        _localValidationError =
            'Please enter a valid salary amount greater than ₹0.';
      });
      return;
    }

    if (widget.staff.staffId <= 0) {
      setState(() {
        _localValidationError =
            'Invalid employee record (staffId > 0 is required).';
      });
      return;
    }

    setState(() {
      _localValidationError = null;
      _isSubmitting = true;
    });

    final notifier = ref.read(
      staffSalaryNotifierProvider(widget.staff.staffId).notifier,
    );
    final success = await notifier.addSalary(
      amount: parsedAmount,
      month: _selectedMonth,
      year: _selectedYear,
    );

    if (!mounted) return;

    if (success) {
      final colors = context.semanticColors;
      final messenger = ScaffoldMessenger.maybeOf(context);
      Navigator.of(context).pop();
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            'Salary of ₹${parsedAmount.toStringAsFixed(0)} paid for ${_months[_selectedMonth - 1]} $_selectedYear',
          ),
          backgroundColor: colors.brandPrimary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      final latestState = ref.read(
        staffSalaryNotifierProvider(widget.staff.staffId),
      );
      setState(() {
        _isSubmitting = false;
        _localValidationError =
            latestState.errorMessage ?? 'Failed to record salary payment.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final salaryState = ref.watch(
      staffSalaryNotifierProvider(widget.staff.staffId),
    );
    final keyboardInset = MediaQuery.of(context).viewInsets.bottom;
    final bottomSafePadding = MediaQuery.of(context).padding.bottom;

    final parsedAmount = double.tryParse(_amountController.text.trim());
    final formattedAmount = (parsedAmount != null && parsedAmount > 0)
        ? '₹${parsedAmount.toStringAsFixed(0)}'
        : '₹0';
    final periodLabel = '${_months[_selectedMonth - 1]} $_selectedYear';
    final isBusy = _isSubmitting || salaryState.isAddingSalary;
    final errorText = _localValidationError ?? salaryState.errorMessage;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: colors.border),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            24 + (keyboardInset > 0 ? 0 : bottomSafePadding),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Subtle Drag Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Sheet Title & Close Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add Staff Salary',
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Record salary disbursement for this employee',
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: isBusy
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 1. Staff Identity Card (Name & Designation)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.brandPrimary.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        widget.staff.initials,
                        style: TextStyle(
                          color: colors.brandPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.staff.fullName,
                            style: TextStyle(
                              color: colors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.staff.role != widget.staff.departmentLabel
                                ? '${widget.staff.role} · ${widget.staff.departmentLabel}'
                                : widget.staff.role,
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 2. Salary Amount Input
              Text(
                'Salary Amount (₹)',
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _amountController,
                enabled: !isBusy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: TextStyle(
                  color: colors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                onChanged: (_) {
                  setState(() {
                    if (_localValidationError != null) {
                      _localValidationError = null;
                    }
                  });
                },
                decoration: InputDecoration(
                  prefixText: '₹ ',
                  prefixStyle: TextStyle(
                    color: colors.brandPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  hintText: 'Enter amount (e.g. 10000)',
                  hintStyle: TextStyle(color: colors.textMuted, fontSize: 14),
                  filled: true,
                  fillColor: colors.background,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: colors.brandPrimary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3 & 4. Salary Month & Year Selectors
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Salary Month',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: colors.background,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: colors.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _selectedMonth,
                              dropdownColor: colors.surfaceContainer,
                              isExpanded: true,
                              icon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: colors.textMuted,
                              ),
                              items: List.generate(12, (index) {
                                return DropdownMenuItem(
                                  value: index + 1,
                                  child: Text(
                                    _months[index],
                                    style: TextStyle(
                                      color: colors.textPrimary,
                                      fontSize: 14,
                                    ),
                                  ),
                                );
                              }),
                              onChanged: isBusy
                                  ? null
                                  : (val) {
                                      if (val != null) {
                                        setState(() {
                                          _selectedMonth = val;
                                          _localValidationError = null;
                                        });
                                      }
                                    },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Salary Year',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: colors.background,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: colors.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _selectedYear,
                              dropdownColor: colors.surfaceContainer,
                              isExpanded: true,
                              icon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: colors.textMuted,
                              ),
                              items: _years.map((y) {
                                return DropdownMenuItem(
                                  value: y,
                                  child: Text(
                                    y.toString(),
                                    style: TextStyle(
                                      color: colors.textPrimary,
                                      fontSize: 14,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: isBusy
                                  ? null
                                  : (val) {
                                      if (val != null) {
                                        setState(() {
                                          _selectedYear = val;
                                          _localValidationError = null;
                                        });
                                      }
                                    },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 5. Payment Summary Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PAYMENT SUMMARY',
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildSummaryRow(
                      label: 'Staff Name',
                      value: widget.staff.fullName,
                      valueColor: colors.textPrimary,
                      labelColor: colors.textSecondary,
                    ),
                    const SizedBox(height: 6),
                    _buildSummaryRow(
                      label: 'Salary Period',
                      value: periodLabel,
                      valueColor: colors.textPrimary,
                      labelColor: colors.textSecondary,
                    ),
                    const SizedBox(height: 6),
                    _buildSummaryRow(
                      label: 'Payment Amount',
                      value: formattedAmount,
                      valueColor: colors.brandPrimary,
                      labelColor: colors.textSecondary,
                      isBoldValue: true,
                    ),
                  ],
                ),
              ),

              if (errorText != null && errorText.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colors.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colors.danger.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: colors.danger,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          errorText,
                          style: TextStyle(
                            color: colors.danger,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // 6. Primary Action Button: Pay Salary
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: isBusy ? null : _submitSalary,
                  icon: isBusy
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.payments_outlined, size: 20),
                  label: Text(
                    isBusy ? 'Processing Payment...' : 'Pay Salary',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.brandPrimary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow({
    required String label,
    required String value,
    required Color valueColor,
    required Color labelColor,
    bool isBoldValue = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: labelColor, fontSize: 13)),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: isBoldValue ? 15 : 13,
            fontWeight: isBoldValue ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class StaffSalaryPage extends ConsumerWidget {
  final StaffMember? staff;

  const StaffSalaryPage({super.key, this.staff});

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _years = [2024, 2025, 2026, 2027];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.semanticColors;
    final authState = ref.watch(authNotifierProvider);
    final dashboardRole = ref.watch(
      dashboardNotifierProvider.select((s) => s.workspaceContext.role),
    );
    final activeRole = PermissionPolicy.resolveUserRole(
      authState.user,
      fallback: dashboardRole,
    );

    final targetStaff = staff;
    if (targetStaff == null ||
        !PermissionPolicy.canAccessStaffSalaryForMember(
          activeRole,
          staffId: targetStaff.staffId,
        )) {
      return ConnectivityGuard(
        child: PageScaffold(
          header: PageHeader(
            title: 'Staff Salary',
            subtitle: 'Payroll records verification',
            onBackTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/dashboard');
              }
            },
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.person_off_outlined,
                      size: 40,
                      color: colors.warning,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Valid Staff Member Required',
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'A valid staff identifier (staffId > 0) is required to view or manage salary records. Silent fallback to staffId = 0 is not permitted.',
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final state = ref.watch(staffSalaryNotifierProvider(targetStaff.staffId));
    final notifier = ref.read(
      staffSalaryNotifierProvider(targetStaff.staffId).notifier,
    );

    return ConnectivityGuard(
      child: PageScaffold(
        header: PageHeader(
          title: 'Staff Salary',
          subtitle: '${targetStaff.fullName}\'s salary history',
          onBackTap: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/dashboard');
            }
          },
        ),
        body: RefreshIndicator(
          onRefresh: () => notifier.loadSalaries(),
          color: colors.brandPrimary,
          backgroundColor: colors.surfaceContainer,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Bar
                AppSearchBar(
                  hintText: 'Search ID, Name...',
                  onChanged: (val) => notifier.setSearchQuery(val),
                ),
                const SizedBox(height: 10),

                // Month Dropdown + Year Dropdown
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainer,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: colors.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: state.selectedMonth,
                            dropdownColor: colors.surfaceContainer,
                            isExpanded: true,
                            icon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: colors.textMuted,
                            ),
                            items: List.generate(12, (index) {
                              return DropdownMenuItem(
                                value: index + 1,
                                child: Text(
                                  _months[index],
                                  style: TextStyle(color: colors.textPrimary),
                                ),
                              );
                            }),
                            onChanged: (val) {
                              if (val != null) {
                                notifier.loadSalaries(month: val);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainer,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: colors.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: state.selectedYear,
                            dropdownColor: colors.surfaceContainer,
                            isExpanded: true,
                            icon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: colors.textMuted,
                            ),
                            items: _years.map((y) {
                              return DropdownMenuItem(
                                value: y,
                                child: Text(
                                  y.toString(),
                                  style: TextStyle(color: colors.textPrimary),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) notifier.loadSalaries(year: val);
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Table Header Labels (AMOUNT / DATE | STATUS)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'AMOUNT  /  PAID DATE',
                        style: TextStyle(
                          color: colors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'STATUS',
                        style: TextStyle(
                          color: colors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Salary Items List
                if (state.isLoading)
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: colors.brandPrimary,
                      ),
                    ),
                  )
                else if (state.errorMessage != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        state.errorMessage!,
                        style: TextStyle(color: colors.danger),
                      ),
                    ),
                  )
                else if (state.filteredSalaries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: Text(
                        'No salary records found.',
                        style: TextStyle(color: colors.textMuted),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.filteredSalaries.length,
                    itemBuilder: (context, index) {
                      final salary = state.filteredSalaries[index];
                      return SalaryCard(salary: salary);
                    },
                  ),

                const SizedBox(height: 12),
                Text(
                  '${state.filteredSalaries.length} entries',
                  style: TextStyle(color: colors.textMuted, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
