import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design/design.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../application/providers/report_providers.dart';
import '../../domain/entities/misc_expense.dart';
import '../../presentation/components/export_service.dart';
import '../widgets/date_range_picker_bottom_sheet.dart';
import '../widgets/report_data_view.dart';
import '../widgets/report_empty_state.dart';
import '../widgets/report_error_state.dart';
import '../widgets/report_kpi_card.dart';
import '../widgets/report_search_bar.dart';
import '../widgets/report_skeleton_loader.dart';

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
    if (!_scrollController.hasClients) return;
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
    final c = context.designColors;
    final t = context.designText;
    final state = ref.watch(miscExpensesNotifierProvider);
    final notifier = ref.read(miscExpensesNotifierProvider.notifier);
    final permissionsAsync = ref.watch(permissionsProvider);

    final double totalExpenses = state.items.fold(
      0.0,
      (sum, item) => sum + item.amount,
    );

    return ConnectivityGuard(
      customSkeleton: SingleChildScrollView(
        child: MaxWidthContainer.data(
          padding: const EdgeInsets.all(DesignSpacing.s16),
          child: Column(
            children: [
              OfflineState(onRetry: () => notifier.refresh()),
              const SizedBox(height: DesignSpacing.s16),
              const ReportSkeletonLoader(),
            ],
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: c.background,
        appBar: DrillDownHeader(
          title: 'Expense Report',
          subtitle: 'Property & Operational Expenses',
          fallbackRoute: '/finance',
          actions: [
            Semantics(
              button: true,
              label: 'Filter dates',
              child: IconButton(
                constraints: const BoxConstraints(
                  minWidth: DesignSpacing.minTouchTarget,
                  minHeight: DesignSpacing.minTouchTarget,
                ),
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
                icon: Icon(
                  CupertinoIcons.calendar,
                  color: c.info.foreground,
                  size: 21,
                ),
                tooltip: 'Filter dates',
              ),
            ),
            PermissionGate(
              capability: 'DATA_EXPORT_ALL',
              hideWhenLocked: true,
              child: Semantics(
                button: true,
                label: 'Export PDF',
                child: IconButton(
                  constraints: const BoxConstraints(
                    minWidth: DesignSpacing.minTouchTarget,
                    minHeight: DesignSpacing.minTouchTarget,
                  ),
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
                    color: c.textPrimary,
                    size: 21,
                  ),
                  tooltip: 'Export PDF',
                ),
              ),
            ),
          ],
        ),
        body: permissionsAsync.hasError
            ? MaxWidthContainer.data(
                padding: const EdgeInsets.all(DesignSpacing.s16),
                child: PermissionDeniedState(
                  title: 'Access Restricted',
                  message:
                      'Unable to verify your permissions for the Expense Report.',
                  onRetry: () => ref.invalidate(permissionsProvider),
                ),
              )
            : Column(
                children: [
                  MaxWidthContainer.data(
                    padding: const EdgeInsets.fromLTRB(
                      DesignSpacing.s16,
                      DesignSpacing.s12,
                      DesignSpacing.s16,
                      DesignSpacing.s8,
                    ),
                    child: ReportSearchBar(
                      hintText: 'Search expenses by category or description...',
                      onChanged: (query) => notifier.setSearch(query),
                    ),
                  ),
                  MaxWidthContainer.data(
                    padding: const EdgeInsets.fromLTRB(
                      DesignSpacing.s16,
                      DesignSpacing.s4,
                      DesignSpacing.s16,
                      DesignSpacing.s12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: ReportKpiCard(
                            title: 'Total Expenses',
                            value: formatInr(totalExpenses),
                            icon: CupertinoIcons.creditcard_fill,
                            accentColor: c.warning.foreground,
                          ),
                        ),
                        const SizedBox(width: DesignSpacing.s12),
                        Expanded(
                          child: ReportKpiCard(
                            title: 'Recorded Logs',
                            value: '${state.items.length}',
                            icon: CupertinoIcons.doc_text_fill,
                            accentColor: c.brandText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      color: c.brandPrimary,
                      onRefresh: () => notifier.refresh(),
                      child: state.isInitialLoading
                          ? const SingleChildScrollView(
                              physics: AlwaysScrollableScrollPhysics(),
                              child: MaxWidthContainer.data(
                                padding: EdgeInsets.symmetric(
                                  horizontal: DesignSpacing.s16,
                                ),
                                child: ReportSkeletonLoader(),
                              ),
                            )
                          : state.failure != null
                          ? SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: MaxWidthContainer.data(
                                padding: const EdgeInsets.all(
                                  DesignSpacing.s16,
                                ),
                                child: ReportErrorState(
                                  errorMessage: state.failure!.message,
                                  onRetry: () => notifier.refresh(),
                                ),
                              ),
                            )
                          : state.items.isEmpty
                          ? SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: MaxWidthContainer.data(
                                padding: const EdgeInsets.all(
                                  DesignSpacing.s16,
                                ),
                                child: ReportEmptyState(
                                  onRetry: () => notifier.refresh(),
                                ),
                              ),
                            )
                          : ReportDataView<MiscExpense>(
                              controller: _scrollController,
                              isLoadingMore: state.isLoadingMore,
                              columns: [
                                ReportTableColumn(
                                  title: 'Category',
                                  cellBuilder: (item) => Text(
                                    item.category,
                                    style: t.bodyStrong.copyWith(
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                                ReportTableColumn(
                                  title: 'Description',
                                  cellBuilder: (item) =>
                                      Text(item.description ?? '-'),
                                ),
                                ReportTableColumn(
                                  title: 'Amount',
                                  isNumeric: true,
                                  cellBuilder: (item) => AmountText(
                                    amount: item.amount,
                                    size: AmountTextSize.body,
                                    color: c.warning.foreground,
                                  ),
                                ),
                                ReportTableColumn(
                                  title: 'Payment Mode',
                                  cellBuilder: (item) => StatusChip(
                                    status: DormInStatus.maintenance,
                                    label: item.paymentMode ?? 'Cash',
                                    compact: true,
                                    showDot: false,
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
      ),
    );
  }

  Widget _buildExpenseCard(BuildContext context, MiscExpense expense) {
    final c = context.designColors;
    final t = context.designText;

    return AppCard(
      padding: DesignSpacing.insetCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  expense.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyStrong.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(width: DesignSpacing.s8),
              AmountText(
                amount: expense.amount,
                size: AmountTextSize.body,
                color: c.warning.foreground,
              ),
            ],
          ),
          if (expense.description != null &&
              expense.description!.isNotEmpty) ...[
            const SizedBox(height: DesignSpacing.s4),
            Text(
              expense.description!,
              style: t.body.copyWith(color: c.textSecondary),
            ),
          ],
          const SizedBox(height: DesignSpacing.s8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusChip(
                status: DormInStatus.maintenance,
                label: 'Mode: ${expense.paymentMode ?? 'Cash'}',
                compact: true,
                showDot: false,
              ),
              if (expense.createdDate != null)
                Text(
                  expense.createdDate.toString().substring(0, 10),
                  style: t.caption.copyWith(color: c.textSecondary).tabular,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
