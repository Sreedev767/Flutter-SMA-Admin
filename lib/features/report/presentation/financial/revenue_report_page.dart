import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/safe_navigation.dart';

import '../../../../core/design_system/components/ios_g2_card.dart';
import '../../../../core/design_system/components/ios_minimal_app_bar.dart';
import '../../../../core/design_system/components/states/app_states.dart';
import '../../../../core/design_system/foundation/colors/app_colors.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../application/providers/report_providers.dart';
import '../../presentation/components/export_service.dart';
import '../widgets/date_range_picker_bottom_sheet.dart';

class RevenueReportPage extends ConsumerWidget {
  const RevenueReportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(revenueSummaryNotifierProvider);
    final notifier = ref.read(revenueSummaryNotifierProvider.notifier);
    final summary = state.summaryData;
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
    final dividerColor = isDark
        ? AppColors.darkSeparator
        : AppColors.lightGroupedSeparator;

    return Scaffold(
      backgroundColor: canvasBg,
      appBar: IosMinimalAppBar(
        title: 'Revenue Summary',
        subtitle: 'Financial Performance & Breakdown',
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
            icon: Icon(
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
                if (path != null && context.mounted) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('Revenue summary exported to $path')),
                  );
                }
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
      body: PermissionGate(
        capability: 'FINANCE_FULL_PNL',
        child: RefreshIndicator(
          color: AppColors.brandRose,
          onRefresh: () => notifier.refresh(),
          child: state.isInitialLoading
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: AppSkeletonLoader(),
                )
              : state.failure != null
              ? AppErrorState(
                  errorMessage: state.failure!.message,
                  onRetry: () => notifier.refresh(),
                )
              : summary == null
              ? AppEmptyState(onRetry: () => notifier.refresh())
              : SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      IosG2Card(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  CupertinoIcons.chart_bar_alt_fill,
                                  size: 18,
                                  color: AppColors.brandRose,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Gross Revenue',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              formatInr(summary.grossRevenue),
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.7,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Combined Room, Food & Misc Revenue',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: IosG2Card(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    CupertinoIcons.checkmark_circle_fill,
                                    size: 18,
                                    color: AppColors.appleGreen,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Total Received',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    formatInr(summary.totalReceived),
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
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    CupertinoIcons.clock_fill,
                                    size: 18,
                                    color: AppColors.appleOrange,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Outstanding Dues',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    formatInr(summary.outstanding),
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
                      const SizedBox(height: 16),
                      IosG2Card(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Revenue Breakdown',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _buildRow(context, 'Room Revenue', summary.roomRevenue),
                            Divider(height: 24, color: dividerColor),
                            _buildRow(context, 'Food Revenue', summary.foodRevenue),
                            Divider(height: 24, color: dividerColor),
                            _buildRow(context, 'Misc Revenue', summary.miscRevenue),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, String label, double val) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: textSecondary)),
        Text(
          formatInr(val),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
      ],
    );
  }
}
