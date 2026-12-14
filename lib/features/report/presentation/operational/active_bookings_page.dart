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
import '../../domain/entities/active_booking.dart';
import '../../presentation/components/export_service.dart';
import '../widgets/date_range_picker_bottom_sheet.dart';

class ActiveBookingsReportPage extends ConsumerStatefulWidget {
  const ActiveBookingsReportPage({super.key});

  @override
  ConsumerState<ActiveBookingsReportPage> createState() =>
      _ActiveBookingsReportPageState();
}

class _ActiveBookingsReportPageState
    extends ConsumerState<ActiveBookingsReportPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(activeBookingsNotifierProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(activeBookingsNotifierProvider);
    final notifier = ref.read(activeBookingsNotifierProvider.notifier);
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

    final totalRevenue = state.items.fold<double>(
      0.0,
      (s, i) => s + i.totalAmount,
    );

    return Scaffold(
      backgroundColor: canvasBg,
      appBar: IosMinimalAppBar(
        title: 'Occupancy & Active Bookings',
        subtitle: 'Live Property Occupancy & Room Status',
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
                  SnackBar(content: Text('Active bookings exported to $path')),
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
              hintText: 'Search by room number, occupant, status...',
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
                              CupertinoIcons.bed_double_fill,
                              size: 16,
                              color: AppColors.brandRose,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Active Bookings',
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
                              CupertinoIcons.money_dollar_circle_fill,
                              size: 16,
                              color: AppColors.appleGreen,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Total Revenue',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatInr(totalRevenue),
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
                  : AppDataTable<ActiveBooking>(
                      columns: [
                        DataTableColumn(
                          title: 'Room Number',
                          cellBuilder: (item) => Text(
                            item.roomNumber ?? 'N/A',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataTableColumn(
                          title: 'Property',
                          cellBuilder: (item) => Text(item.propertyName),
                        ),
                        DataTableColumn(
                          title: 'Total Amount',
                          cellBuilder: (item) =>
                              Text(formatInr(item.totalAmount)),
                        ),
                        DataTableColumn(
                          title: 'Booking Status',
                          cellBuilder: (item) => AppBadge(
                            label: item.bookingStatus.toUpperCase(),
                            variant: AppBadgeVariant.success,
                          ),
                        ),
                      ],
                      items: state.items,
                      mobileCardBuilder: (item) =>
                          _buildBookingCard(context, item),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(BuildContext context, ActiveBooking booking) {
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
                  'Room ${booking.roomNumber ?? 'N/A'}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                AppBadge(
                  label: booking.bookingStatus.toUpperCase(),
                  variant: AppBadgeVariant.success,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Property: ${booking.propertyName}',
              style: TextStyle(fontSize: 13, color: textSecondary),
            ),
            if (booking.occupants != null && booking.occupants!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Occupants: ${booking.occupants}',
                style: TextStyle(fontSize: 12.5, color: textSecondary),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Amount: ${formatInr(booking.totalAmount)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandRose,
                  ),
                ),
                Text(
                  'Status: ${booking.paymentStatus}',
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
