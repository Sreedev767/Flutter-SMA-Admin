import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design/design.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../application/providers/report_providers.dart';
import '../../domain/entities/occupant_report_item.dart';
import '../../presentation/components/export_service.dart';
import '../widgets/date_range_picker_bottom_sheet.dart';
import '../widgets/report_data_view.dart';
import '../widgets/report_empty_state.dart';
import '../widgets/report_error_state.dart';
import '../widgets/report_kpi_card.dart';
import '../widgets/report_search_bar.dart';
import '../widgets/report_skeleton_loader.dart';

class OccupantsReportPage extends ConsumerStatefulWidget {
  const OccupantsReportPage({super.key});

  @override
  ConsumerState<OccupantsReportPage> createState() =>
      _OccupantsReportPageState();
}

class _OccupantsReportPageState extends ConsumerState<OccupantsReportPage> {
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
      ref.read(occupantsReportNotifierProvider.notifier).loadMore();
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
    final state = ref.watch(occupantsReportNotifierProvider);
    final notifier = ref.read(occupantsReportNotifierProvider.notifier);
    final permissionsAsync = ref.watch(permissionsProvider);

    final activeCount = state.items
        .where((i) => i.isActive && !i.isCheckedOut)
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
          title: 'Resident Directory',
          subtitle: 'Occupant Registrations & Active Status',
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
                        content: Text('Occupant directory exported to $path'),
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
                      'Unable to verify your permissions for Resident Directory.',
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
                      hintText: 'Search occupants by name, mobile, email...',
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
                            title: 'Total Residents',
                            value: '${state.items.length}',
                            icon: CupertinoIcons.person_2_fill,
                            accentColor: c.brandText,
                          ),
                        ),
                        const SizedBox(width: DesignSpacing.s12),
                        Expanded(
                          child: ReportKpiCard(
                            title: 'Active In-House',
                            value: '$activeCount',
                            icon: CupertinoIcons
                                .person_crop_circle_badge_checkmark,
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
                          : ReportDataView<OccupantReportItem>(
                              controller: _scrollController,
                              isLoadingMore: state.isLoadingMore,
                              columns: [
                                ReportTableColumn(
                                  title: 'Resident Name',
                                  cellBuilder: (item) => Text(
                                    item.fullName,
                                    style: t.bodyStrong.copyWith(
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                                ReportTableColumn(
                                  title: 'Room',
                                  cellBuilder: (item) =>
                                      Text(item.roomNumber ?? 'N/A'),
                                ),
                                ReportTableColumn(
                                  title: 'Mobile',
                                  cellBuilder: (item) =>
                                      Text(item.mobile ?? 'N/A'),
                                ),
                                ReportTableColumn(
                                  title: 'Status',
                                  cellBuilder: (item) => StatusChip(
                                    status: (item.isActive && !item.isCheckedOut)
                                        ? DormInStatus.paid
                                        : DormInStatus.maintenance,
                                    label: item.isCheckedOut
                                        ? 'CHECKED OUT'
                                        : 'ACTIVE',
                                    compact: true,
                                    showDot: false,
                                  ),
                                ),
                              ],
                              items: state.items,
                              mobileCardBuilder: (item) =>
                                  _buildOccupantCard(context, item),
                            ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildOccupantCard(BuildContext context, OccupantReportItem item) {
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
                  item.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyStrong.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(width: DesignSpacing.s8),
              StatusChip(
                status: (item.isActive && !item.isCheckedOut)
                    ? DormInStatus.paid
                    : DormInStatus.maintenance,
                label: item.isCheckedOut ? 'CHECKED OUT' : 'ACTIVE',
                compact: true,
                showDot: false,
              ),
            ],
          ),
          const SizedBox(height: DesignSpacing.s8),
          if (item.roomNumber != null)
            Text(
              'Room: ${item.roomNumber}',
              style: t.labelCompact.copyWith(color: c.info.foreground),
            ),
          if (item.mobile != null && item.mobile!.isNotEmpty) ...[
            const SizedBox(height: DesignSpacing.s4),
            Text(
              'Mobile: ${item.mobile}',
              style: t.caption.copyWith(color: c.textSecondary),
            ),
          ],
          if (item.email != null && item.email!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'Email: ${item.email}',
              style: t.caption.copyWith(color: c.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
