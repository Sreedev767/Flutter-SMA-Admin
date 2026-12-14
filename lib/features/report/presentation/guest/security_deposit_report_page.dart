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
import '../../domain/entities/security_deposit_report_item.dart';
import '../../presentation/components/export_service.dart';
import '../widgets/date_range_picker_bottom_sheet.dart';

class SecurityDepositReportPage extends ConsumerStatefulWidget {
  const SecurityDepositReportPage({super.key});

  @override
  ConsumerState<SecurityDepositReportPage> createState() =>
      _SecurityDepositReportPageState();
}

class _SecurityDepositReportPageState
    extends ConsumerState<SecurityDepositReportPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(securityDepositNotifierProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(securityDepositNotifierProvider);
    final notifier = ref.read(securityDepositNotifierProvider.notifier);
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

    final double totalDeposit = state.items.fold(
      0.0,
      (sum, item) => sum + item.securityDeposit,
    );
    final int pendingRefunds = state.items
        .where((i) => i.refundStatus?.toLowerCase() == 'pending')
        .length;

    return Scaffold(
      backgroundColor: canvasBg,
      appBar: IosMinimalAppBar(
        title: 'Security Deposit Report',
        subtitle: 'Guest Deposit Holds & Pending Refunds',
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
                  SnackBar(
                    content: Text('Security deposits exported to $path'),
                  ),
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
              hintText: 'Search by occupant name, booking code...',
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
                              CupertinoIcons.shield_fill,
                              size: 16,
                              color: AppColors.brandRose,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Total Deposits',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatInr(totalDeposit),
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
                              CupertinoIcons.clock_fill,
                              size: 16,
                              color: AppColors.appleOrange,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Pending Refunds',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$pendingRefunds',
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
                  : AppDataTable<SecurityDepositReportItem>(
                      columns: [
                        DataTableColumn(
                          title: 'Resident Name',
                          cellBuilder: (item) => Text(
                            item.fullName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataTableColumn(
                          title: 'Deposit Amount',
                          cellBuilder: (item) =>
                              Text(formatInr(item.securityDeposit)),
                        ),
                        DataTableColumn(
                          title: 'Booking Code',
                          cellBuilder: (item) =>
                              Text(item.bookingCode ?? '#${item.bookingId}'),
                        ),
                        DataTableColumn(
                          title: 'Refund Status',
                          cellBuilder: (item) => AppBadge(
                            label: item.refundStatus ?? 'Pending',
                            variant:
                                (item.refundStatus?.toLowerCase() == 'refunded')
                                ? AppBadgeVariant.success
                                : AppBadgeVariant.warning,
                          ),
                        ),
                      ],
                      items: state.items,
                      mobileCardBuilder: (item) =>
                          _buildDepositCard(context, item),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDepositCard(
    BuildContext context,
    SecurityDepositReportItem item,
  ) {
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
                  item.fullName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                Text(
                  formatInr(item.securityDeposit),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandRose,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Booking: ${item.bookingCode ?? '#${item.bookingId}'}',
                  style: TextStyle(fontSize: 13, color: textSecondary),
                ),
                AppBadge(
                  label: item.refundStatus ?? 'Pending',
                  variant: (item.refundStatus?.toLowerCase() == 'refunded')
                      ? AppBadgeVariant.success
                      : AppBadgeVariant.warning,
                ),
              ],
            ),
            if (item.roomNumber != null) ...[
              const SizedBox(height: 4),
              Text(
                'Room: ${item.roomNumber} (${item.propertyName})',
                style: TextStyle(fontSize: 12.5, color: textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
