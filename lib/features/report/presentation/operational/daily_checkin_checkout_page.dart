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
import '../../application/providers/report_providers.dart';
import '../../domain/entities/daily_checkin_checkout.dart';
import '../../presentation/components/export_service.dart';
import '../widgets/date_range_picker_bottom_sheet.dart';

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
    final state = ref.watch(checkinCheckoutNotifierProvider);
    final notifier = ref.read(checkinCheckoutNotifierProvider.notifier);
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

    final checkedInCount = state.items
        .where((i) => i.bookingStatus.toLowerCase() == 'checkedin')
        .length;

    return Scaffold(
      backgroundColor: canvasBg,
      appBar: IosMinimalAppBar(
        title: 'Daily Check-in / Check-out',
        subtitle: 'Guest Arrivals & Departures Logs',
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
                  SnackBar(content: Text('Report exported to $path')),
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
              hintText: 'Search movement logs...',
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
                              CupertinoIcons.arrow_right_arrow_left,
                              size: 16,
                              color: AppColors.brandRose,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Total Movements',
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
                              CupertinoIcons.arrow_down_right_circle_fill,
                              size: 16,
                              color: AppColors.appleGreen,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Checked-In',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$checkedInCount',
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
                  : AppDataTable<DailyCheckinCheckout>(
                      columns: [
                        DataTableColumn(
                          title: 'Room Number',
                          cellBuilder: (item) => Text(
                            item.roomNumber ?? 'N/A',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataTableColumn(
                          title: 'Occupants',
                          cellBuilder: (item) => Text(item.occupants ?? 'N/A'),
                        ),
                        DataTableColumn(
                          title: 'Check-in Date',
                          cellBuilder: (item) => Text(
                            item.checkInDate != null
                                ? item.checkInDate.toString().substring(0, 10)
                                : 'N/A',
                          ),
                        ),
                        DataTableColumn(
                          title: 'Status',
                          cellBuilder: (item) => AppBadge(
                            label: item.bookingStatus.toUpperCase(),
                            variant: AppBadgeVariant.success,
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
    );
  }

  Widget _buildMovementCard(BuildContext context, DailyCheckinCheckout log) {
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
                  'Room ${log.roomNumber ?? 'N/A'}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                AppBadge(
                  label: log.bookingStatus.toUpperCase(),
                  variant: AppBadgeVariant.success,
                ),
              ],
            ),
            if (log.occupants != null && log.occupants!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Occupants: ${log.occupants}',
                style: TextStyle(fontSize: 13, color: textSecondary),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'In: ${log.checkInDate != null ? log.checkInDate.toString().substring(0, 10) : 'N/A'}',
                  style: TextStyle(fontSize: 12, color: textSecondary),
                ),
                Text(
                  'Out: ${log.checkOutDate != null ? log.checkOutDate.toString().substring(0, 10) : 'N/A'}',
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
