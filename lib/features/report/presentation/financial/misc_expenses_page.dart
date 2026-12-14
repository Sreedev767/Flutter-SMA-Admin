import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/safe_navigation.dart';

import '../../../../core/design_system/components/feedback/app_badge.dart';
import '../../../../core/design_system/components/inputs/app_search_bar.dart';
import '../../../../core/design_system/components/ios_g2_card.dart';
import '../../../../core/design_system/components/ios_minimal_app_bar.dart';
import '../../../../core/design_system/components/states/app_states.dart';
import '../../../../core/design_system/components/tables/app_data_table.dart';
import '../../../../core/design_system/foundation/colors/app_colors.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../application/providers/report_providers.dart';
import '../../domain/entities/misc_expense.dart';
import '../../presentation/components/export_service.dart';
import '../widgets/date_range_picker_bottom_sheet.dart';

class MiscExpensesPage extends ConsumerStatefulWidget {
  const MiscExpensesPage({super.key});

  @override
  ConsumerState<MiscExpensesPage> createState() => _MiscExpensesPageState();
}

class _MiscExpensesPageState extends ConsumerState<MiscExpensesPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(miscExpensesNotifierProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(miscExpensesNotifierProvider);
    final notifier = ref.read(miscExpensesNotifierProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvasBg = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final double totalExpenses = state.items.fold(
      0.0,
      (sum, item) => sum + item.amount,
    );

    return Scaffold(
      backgroundColor: canvasBg,
      appBar: IosMinimalAppBar(
        title: 'Expense Report',
        subtitle: 'Property & Operational Expenses',
        onBack: () => context.safePop(fallbackRoute: '/finance'),
        actions: [
          IconButton(
            onPressed: () {
              DateRangePickerBottomSheet.show(
                context,
                initialFilter: state.filter,
                onConfirm: (from, to, preset) {
                  notifier.setDateRange(
                    fromDate: from,
                    toDate: to,
                    preset: preset,
                  );
                },
              );
            },
            icon: const Icon(
              CupertinoIcons.calendar,
              color: AppColors.appleBlue,
              size: 21,
            ),
            tooltip: 'Filter dates',
          ),
          PermissionGate(
            capability: 'DATA_EXPORT_ALL',
            hideWhenLocked: true,
            child: IconButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final path = await notifier.export(ExportType.pdf);
                if (!mounted || path == null) return;
                messenger.showSnackBar(
                  SnackBar(content: Text('Expenses exported to $path')),
                );
              },
              icon: Icon(
                CupertinoIcons.square_arrow_up,
                color: textPrimary,
                size: 21,
              ),
              tooltip: 'Export PDF',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: AppSearchBar(
              hintText: 'Search expenses by category or description...',
              onChanged: (query) => notifier.setSearch(query),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Row(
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
                              CupertinoIcons.creditcard_fill,
                              size: 16,
                              color: AppColors.appleOrange,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Total Expenses',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatInr(totalExpenses),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: IosG2Card(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              CupertinoIcons.doc_text_fill,
                              size: 16,
                              color: AppColors.brandRose,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Recorded Logs',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${state.items.length}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.brandRose,
              onRefresh: () => notifier.refresh(),
              child: state.isInitialLoading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: AppSkeletonLoader(),
                    )
                  : state.failure != null
                  ? AppErrorState(
                      errorMessage: state.failure!.message,
                      onRetry: () => notifier.refresh(),
                    )
                  : state.items.isEmpty
                  ? AppEmptyState(onRetry: () => notifier.refresh())
                  : AppDataTable<MiscExpense>(
                      columns: [
                        DataTableColumn(
                          title: 'Category',
                          cellBuilder: (item) => Text(
                            item.category,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataTableColumn(
                          title: 'Description',
                          cellBuilder: (item) => Text(item.description ?? '-'),
                        ),
                        DataTableColumn(
                          title: 'Amount',
                          cellBuilder: (item) => Text(
                            formatInr(item.amount),
                            style: const TextStyle(
                              color: AppColors.appleOrange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        DataTableColumn(
                          title: 'Payment Mode',
                          cellBuilder: (item) => AppBadge(
                            label: item.paymentMode ?? 'Cash',
                            variant: AppBadgeVariant.neutral,
                          ),
                        ),
                      ],
                      items: state.items,
                      mobileCardBuilder: (item) =>
                          _buildExpenseCard(context, item),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseCard(BuildContext context, MiscExpense expense) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: IosG2Card(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  expense.category,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                Text(
                  formatInr(expense.amount),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.appleOrange,
                  ),
                ),
              ],
            ),
            if (expense.description != null &&
                expense.description!.isNotEmpty) ...[
              const SizedBox(height: 5),
              Text(
                expense.description!,
                style: TextStyle(fontSize: 13, color: textSecondary),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppBadge(
                  label: 'Mode: ${expense.paymentMode ?? 'Cash'}',
                  variant: AppBadgeVariant.neutral,
                ),
                if (expense.createdDate != null)
                  Text(
                    expense.createdDate.toString().substring(0, 10),
                    style: TextStyle(fontSize: 12, color: textSecondary),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
