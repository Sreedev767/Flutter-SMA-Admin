import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design/design.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../application/providers/report_providers.dart';
import '../../domain/entities/daily_checkin_checkout.dart';
import '../../presentation/components/export_service.dart';
import '../widgets/date_range_picker_bottom_sheet.dart';
import '../widgets/report_data_view.dart';
import '../widgets/report_empty_state.dart';
import '../widgets/report_error_state.dart';
import '../widgets/report_kpi_card.dart';
import '../widgets/report_search_bar.dart';
import '../widgets/report_skeleton_loader.dart';

class DailyCheckinCheckoutPage extends ConsumerStatefulWidget {
  const DailyCheckinCheckoutPage({super.key});

  @override
  ConsumerState<DailyCheckinCheckoutPage> createState() =>
      _DailyCheckinCheckoutPageState();
}

class _DailyCheckinCheckoutPageState
    extends ConsumerState<DailyCheckinCheckoutPage> {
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
      ref.read(checkinCheckoutNotifierProvider.notifier).loadMore();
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
    final state = ref.watch(checkinCheckoutNotifierProvider);
    final notifier = ref.read(checkinCheckoutNotifierProvider.notifier);
    final permissionsAsync = ref.watch(permissionsProvider);

    final checkedInCount = state.items
        .where((i) => i.bookingStatus.toLowerCase() == 'checkedin')
        .length;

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
          title: 'Daily Check-in / Check-out',
          subtitle: 'Guest Arrivals & Departures Logs',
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
                      SnackBar(content: Text('Report exported to $path')),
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
                      'Unable to verify your permissions for Check-in / Check-out Logs.',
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
                      hintText: 'Search movement logs...',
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
                            title: 'Total Movements',
                            value: '${state.items.length}',
                            icon: CupertinoIcons.arrow_right_arrow_left,
                            accentColor: c.brandText,
                          ),
                        ),
                        const SizedBox(width: DesignSpacing.s12),
                        Expanded(
                          child: ReportKpiCard(
                            title: 'Checked-In',
                            value: '$checkedInCount',
                            icon: CupertinoIcons.arrow_down_right_circle_fill,
                            accentColor: c.statusPaid.foreground,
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
                          : ReportDataView<DailyCheckinCheckout>(
                              controller: _scrollController,
                              isLoadingMore: state.isLoadingMore,
                              columns: [
                                ReportTableColumn(
                                  title: 'Room Number',
                                  cellBuilder: (item) => Text(
                                    item.roomNumber ?? 'N/A',
                                    style: t.bodyStrong.copyWith(
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                                ReportTableColumn(
                                  title: 'Occupants',
                                  cellBuilder: (item) =>
                                      Text(item.occupants ?? 'N/A'),
                                ),
                                ReportTableColumn(
                                  title: 'Check-in Date',
                                  cellBuilder: (item) => Text(
                                    item.checkInDate != null
                                        ? item.checkInDate.toString().substring(
                                            0,
                                            10,
                                          )
                                        : 'N/A',
                                  ),
                                ),
                                ReportTableColumn(
                                  title: 'Status',
                                  cellBuilder: (item) => StatusChip(
                                    status: DormInStatus.paid,
                                    label: item.bookingStatus.toUpperCase(),
                                    compact: true,
                                    showDot: false,
                                  ),
                                ),
                              ],
                              items: state.items,
                              mobileCardBuilder: (item) =>
                                  _buildMovementCard(context, item),
                            ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildMovementCard(BuildContext context, DailyCheckinCheckout log) {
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
                  'Room ${log.roomNumber ?? 'N/A'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyStrong.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(width: DesignSpacing.s8),
              StatusChip(
                status: DormInStatus.paid,
                label: log.bookingStatus.toUpperCase(),
                compact: true,
                showDot: false,
              ),
            ],
          ),
          if (log.occupants != null && log.occupants!.isNotEmpty) ...[
            const SizedBox(height: DesignSpacing.s8),
            Text(
              'Occupants: ${log.occupants}',
              style: t.caption.copyWith(color: c.textSecondary),
            ),
          ],
          const SizedBox(height: DesignSpacing.s8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'In: ${log.checkInDate != null ? log.checkInDate.toString().substring(0, 10) : 'N/A'}',
                style: t.caption.copyWith(color: c.textSecondary).tabular,
              ),
              Text(
                'Out: ${log.checkOutDate != null ? log.checkOutDate.toString().substring(0, 10) : 'N/A'}',
                style: t.caption.copyWith(color: c.textSecondary).tabular,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
