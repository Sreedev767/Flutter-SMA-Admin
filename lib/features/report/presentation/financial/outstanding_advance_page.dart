import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design/design.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../application/providers/report_providers.dart';
import '../../domain/entities/outstanding_advance.dart';
import '../../presentation/components/export_service.dart';
import '../widgets/date_range_picker_bottom_sheet.dart';
import '../widgets/report_data_view.dart';
import '../widgets/report_empty_state.dart';
import '../widgets/report_error_state.dart';
import '../widgets/report_kpi_card.dart';
import '../widgets/report_search_bar.dart';
import '../widgets/report_skeleton_loader.dart';

class OutstandingAdvancePage extends ConsumerStatefulWidget {
  const OutstandingAdvancePage({super.key});

  @override
  ConsumerState<OutstandingAdvancePage> createState() =>
      _OutstandingAdvancePageState();
}

class _OutstandingAdvancePageState
    extends ConsumerState<OutstandingAdvancePage> {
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
      ref.read(outstandingAdvanceNotifierProvider.notifier).loadMore();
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
    final state = ref.watch(outstandingAdvanceNotifierProvider);
    final notifier = ref.read(outstandingAdvanceNotifierProvider.notifier);
    final permissionsAsync = ref.watch(permissionsProvider);

    final double totalOutstanding = state.items.fold(
      0.0,
      (sum, item) => sum + item.outstandingAmount,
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
          title: 'Outstanding Advance',
          subtitle: 'Financial Dues & Pending Balances',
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
                      SnackBar(
                        content: Text('Outstanding advance exported to $path'),
                      ),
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
                      'Unable to verify your permissions for Outstanding Advance.',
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
                      hintText: 'Search by booking ID...',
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
                            title: 'Total Dues',
                            value: formatInr(totalOutstanding),
                            icon: CupertinoIcons.clock_fill,
                            accentColor: c.statusDue.foreground,
                          ),
                        ),
                        const SizedBox(width: DesignSpacing.s12),
                        Expanded(
                          child: ReportKpiCard(
                            title: 'Pending Bookings',
                            value: '${state.items.length}',
                            icon: CupertinoIcons.bookmark_fill,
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
                          : ReportDataView<OutstandingAdvance>(
                              controller: _scrollController,
                              isLoadingMore: state.isLoadingMore,
                              columns: [
                                ReportTableColumn(
                                  title: 'Booking ID',
                                  cellBuilder: (item) => Text(
                                    '#${item.bookingId}',
                                    style: t.bodyStrong
                                        .copyWith(color: c.textPrimary)
                                        .tabular,
                                  ),
                                ),
                                ReportTableColumn(
                                  title: 'Total Amount',
                                  isNumeric: true,
                                  cellBuilder: (item) => AmountText(
                                    amount: item.totalAmount,
                                    size: AmountTextSize.body,
                                  ),
                                ),
                                ReportTableColumn(
                                  title: 'Paid Amount',
                                  isNumeric: true,
                                  cellBuilder: (item) => AmountText(
                                    amount: item.paidAmount,
                                    size: AmountTextSize.body,
                                    color: c.statusPaid.foreground,
                                  ),
                                ),
                                ReportTableColumn(
                                  title: 'Outstanding Due',
                                  isNumeric: true,
                                  cellBuilder: (item) => StatusChip(
                                    status: DormInStatus.due,
                                    label: formatInr(item.outstandingAmount),
                                    compact: true,
                                    showDot: false,
                                  ),
                                ),
                              ],
                              items: state.items,
                              mobileCardBuilder: (item) =>
                                  _buildAdvanceCard(context, item),
                            ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildAdvanceCard(BuildContext context, OutstandingAdvance item) {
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
                  'Booking #${item.bookingId}',
                  style: t.bodyStrong.copyWith(color: c.textPrimary).tabular,
                ),
              ),
              const SizedBox(width: DesignSpacing.s8),
              StatusChip(
                status: DormInStatus.due,
                label: 'Due: ${formatInr(item.outstandingAmount)}',
                compact: true,
                showDot: false,
              ),
            ],
          ),
          const SizedBox(height: DesignSpacing.s12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total: ${formatInr(item.totalAmount)}',
                style: t.caption.copyWith(color: c.textSecondary).tabular,
              ),
              Text(
                'Paid: ${formatInr(item.paidAmount)}',
                style: t.labelCompact
                    .copyWith(color: c.statusPaid.foreground)
                    .tabular,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
