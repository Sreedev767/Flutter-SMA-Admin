import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design/design.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../application/providers/report_providers.dart';
import '../../presentation/components/export_service.dart';
import '../widgets/date_range_picker_bottom_sheet.dart';
import '../widgets/report_empty_state.dart';
import '../widgets/report_error_state.dart';
import '../widgets/report_skeleton_loader.dart';

class RevenueReportPage extends ConsumerWidget {
  const RevenueReportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.designColors;
    final t = context.designText;
    final state = ref.watch(revenueSummaryNotifierProvider);
    final notifier = ref.read(revenueSummaryNotifierProvider.notifier);
    final permissionsAsync = ref.watch(permissionsProvider);
    final summary = state.summaryData;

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
          title: 'Revenue Summary',
          subtitle: 'Financial Performance & Breakdown',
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
                    if (path != null && context.mounted) {
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Revenue summary exported to $path'),
                        ),
                      );
                    }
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
                      'Unable to verify your permissions for Revenue Summary.',
                  onRetry: () => ref.invalidate(permissionsProvider),
                ),
              )
            : PermissionGate(
                capability: 'FINANCE_FULL_PNL',
                child: RefreshIndicator(
                  color: c.brandPrimary,
                  onRefresh: () => notifier.refresh(),
                  child: state.isInitialLoading
                      ? const SingleChildScrollView(
                          physics: AlwaysScrollableScrollPhysics(),
                          child: MaxWidthContainer.data(
                            padding: EdgeInsets.all(DesignSpacing.s16),
                            child: ReportSkeletonLoader(),
                          ),
                        )
                      : state.failure != null
                      ? SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: MaxWidthContainer.data(
                            padding: const EdgeInsets.all(DesignSpacing.s16),
                            child: ReportErrorState(
                              errorMessage: state.failure!.message,
                              onRetry: () => notifier.refresh(),
                            ),
                          ),
                        )
                      : summary == null
                      ? SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: MaxWidthContainer.data(
                            padding: const EdgeInsets.all(DesignSpacing.s16),
                            child: ReportEmptyState(
                              onRetry: () => notifier.refresh(),
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: MaxWidthContainer.data(
                            padding: const EdgeInsets.fromLTRB(
                              DesignSpacing.s16,
                              DesignSpacing.s16,
                              DesignSpacing.s16,
                              110,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AppCard(
                                  padding: const EdgeInsets.all(
                                    DesignSpacing.s20,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            CupertinoIcons.chart_bar_alt_fill,
                                            size: 18,
                                            color: c.brandText,
                                          ),
                                          const SizedBox(
                                            width: DesignSpacing.s8,
                                          ),
                                          Text(
                                            'Gross Revenue',
                                            style: t.labelCompact.copyWith(
                                              color: c.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: DesignSpacing.s8),
                                      AmountText(
                                        amount: summary.grossRevenue,
                                        size: AmountTextSize.display,
                                      ),
                                      const SizedBox(height: DesignSpacing.s4),
                                      Text(
                                        'Combined Room, Food & Misc Revenue',
                                        style: t.caption.copyWith(
                                          color: c.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: DesignSpacing.s12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: AppCard(
                                        padding: DesignSpacing.insetCard,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              CupertinoIcons
                                                  .checkmark_circle_fill,
                                              size: 18,
                                              color: c.statusPaid.foreground,
                                            ),
                                            const SizedBox(
                                              height: DesignSpacing.s8,
                                            ),
                                            Text(
                                              'Total Received',
                                              style: t.caption.copyWith(
                                                color: c.textSecondary,
                                              ),
                                            ),
                                            const SizedBox(
                                              height: DesignSpacing.s4,
                                            ),
                                            AmountText(
                                              amount: summary.totalReceived,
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
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              CupertinoIcons.clock_fill,
                                              size: 18,
                                              color: c.statusDue.foreground,
                                            ),
                                            const SizedBox(
                                              height: DesignSpacing.s8,
                                            ),
                                            Text(
                                              'Outstanding Dues',
                                              style: t.caption.copyWith(
                                                color: c.textSecondary,
                                              ),
                                            ),
                                            const SizedBox(
                                              height: DesignSpacing.s4,
                                            ),
                                            AmountText(
                                              amount: summary.outstanding,
                                              size: AmountTextSize.title,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: DesignSpacing.s16),
                                AppCard(
                                  padding: const EdgeInsets.all(
                                    DesignSpacing.s20,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Revenue Breakdown',
                                        style: t.titleSmall.copyWith(
                                          color: c.textPrimary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: DesignSpacing.s16),
                                      _buildRow(
                                        context,
                                        'Room Revenue',
                                        summary.roomRevenue,
                                      ),
                                      Divider(
                                        height: DesignSpacing.s24,
                                        color: c.divider,
                                      ),
                                      _buildRow(
                                        context,
                                        'Food Revenue',
                                        summary.foodRevenue,
                                      ),
                                      Divider(
                                        height: DesignSpacing.s24,
                                        color: c.divider,
                                      ),
                                      _buildRow(
                                        context,
                                        'Misc Revenue',
                                        summary.miscRevenue,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, String label, double val) {
    final c = context.designColors;
    final t = context.designText;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.body.copyWith(color: c.textSecondary),
          ),
        ),
        const SizedBox(width: DesignSpacing.s8),
        AmountText(amount: val, size: AmountTextSize.body),
      ],
    );
  }
}
