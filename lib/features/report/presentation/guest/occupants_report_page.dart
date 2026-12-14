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
import '../../domain/entities/occupant_report_item.dart';
import '../../presentation/components/export_service.dart';
import '../widgets/date_range_picker_bottom_sheet.dart';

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
    final state = ref.watch(occupantsReportNotifierProvider);
    final notifier = ref.read(occupantsReportNotifierProvider.notifier);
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

    final activeCount = state.items
        .where((i) => i.isActive && !i.isCheckedOut)
        .length;

    return Scaffold(
      backgroundColor: canvasBg,
      appBar: IosMinimalAppBar(
        title: 'Resident Directory',
        subtitle: 'Occupant Registrations & Active Status',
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
                    content: Text('Occupant directory exported to $path'),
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
              hintText: 'Search occupants by name, mobile, email...',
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
                              CupertinoIcons.person_2_fill,
                              size: 16,
                              color: AppColors.brandRose,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Total Residents',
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
                              CupertinoIcons.person_crop_circle_badge_checkmark,
                              size: 16,
                              color: AppColors.appleGreen,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Active In-House',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$activeCount',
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
                  : AppDataTable<OccupantReportItem>(
                      columns: [
                        DataTableColumn(
                          title: 'Resident Name',
                          cellBuilder: (item) => Text(
                            item.fullName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataTableColumn(
                          title: 'Room',
                          cellBuilder: (item) => Text(item.roomNumber ?? 'N/A'),
                        ),
                        DataTableColumn(
                          title: 'Mobile',
                          cellBuilder: (item) => Text(item.mobile ?? 'N/A'),
                        ),
                        DataTableColumn(
                          title: 'Status',
                          cellBuilder: (item) => AppBadge(
                            label: item.isCheckedOut ? 'CHECKED OUT' : 'ACTIVE',
                            variant: (item.isActive && !item.isCheckedOut)
                                ? AppBadgeVariant.success
                                : AppBadgeVariant.neutral,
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
    );
  }

  Widget _buildOccupantCard(BuildContext context, OccupantReportItem item) {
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
                AppBadge(
                  label: item.isCheckedOut ? 'CHECKED OUT' : 'ACTIVE',
                  variant: (item.isActive && !item.isCheckedOut)
                      ? AppBadgeVariant.success
                      : AppBadgeVariant.neutral,
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (item.roomNumber != null)
              Text(
                'Room: ${item.roomNumber}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.appleBlue,
                ),
              ),
            if (item.mobile != null && item.mobile!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Mobile: ${item.mobile}',
                style: TextStyle(fontSize: 13, color: textSecondary),
              ),
            ],
            if (item.email != null && item.email!.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                'Email: ${item.email}',
                style: TextStyle(fontSize: 12.5, color: textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
