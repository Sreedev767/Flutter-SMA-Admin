import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/safe_navigation.dart';

import '../../../../core/design_system/components/feedback/app_badge.dart';
import '../../../../core/design_system/components/inputs/app_search_bar.dart';
import '../../../../core/design_system/components/ios_g2_card.dart';
import '../../../../core/design_system/components/ios_minimal_app_bar.dart';
import '../../../../core/design_system/components/states/app_states.dart';
import '../../../../core/design_system/foundation/colors/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../application/providers/report_providers.dart';
import '../../domain/entities/payment_log.dart';
import '../widgets/date_range_picker_bottom_sheet.dart';

class PaymentLogsPage extends ConsumerStatefulWidget {
  const PaymentLogsPage({super.key});

  @override
  ConsumerState<PaymentLogsPage> createState() => _PaymentLogsPageState();
}

class _PaymentLogsPageState extends ConsumerState<PaymentLogsPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(paymentLogsNotifierProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[dt.month - 1];
    final day = dt.day.toString().padLeft(2, '0');
    final year = dt.year;
    final hour24 = dt.hour;
    final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = hour24 >= 12 ? 'PM' : 'AM';
    return '$day $month $year, $hour12:$minute $period';
  }

  AppBadgeVariant _resolveBadgeVariant(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'success':
      case 'completed':
        return AppBadgeVariant.success;
      case 'pending':
        return AppBadgeVariant.warning;
      case 'failed':
      case 'cancelled':
      case 'reversed':
        return AppBadgeVariant.danger;
      default:
        return AppBadgeVariant.neutral;
    }
  }

  Widget _buildTransactionCard(BuildContext context, PaymentLog log) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: IosG2Card(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (log.paidOn != null) ...[
                    Text(
                      _formatDateTime(log.paidOn!),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                  ],
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '#${log.paymentLogId}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      if (log.bookingId != null) ...[
                        Text(
                          ' / ',
                          style: TextStyle(fontSize: 12, color: textSecondary),
                        ),
                        Text(
                          'Booking #${log.bookingId}',
                          style: TextStyle(fontSize: 13, color: textSecondary),
                        ),
                      ],
                    ],
                  ),
                  if ((log.paymentMode != null &&
                          log.paymentMode!.trim().isNotEmpty) ||
                      (log.transactionRef != null &&
                          log.transactionRef!.trim().isNotEmpty)) ...[
                    const SizedBox(height: 3),
                    Text(
                      [
                        if (log.paymentMode != null &&
                            log.paymentMode!.trim().isNotEmpty)
                          log.paymentMode!.trim(),
                        if (log.transactionRef != null &&
                            log.transactionRef!.trim().isNotEmpty)
                          'Ref: ${log.transactionRef!.trim()}',
                      ].join(' / '),
                      style: TextStyle(fontSize: 12, color: textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  CurrencyFormatter.format(log.amount),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                AppBadge(
                  label: log.paymentStatus.toUpperCase(),
                  variant: _resolveBadgeVariant(log.paymentStatus),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(paymentLogsNotifierProvider);
    final notifier = ref.read(paymentLogsNotifierProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvasBg = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    return Scaffold(
      backgroundColor: canvasBg,
      appBar: IosMinimalAppBar(
        title: 'Payment Logs',
        subtitle: 'Audit Transaction History',
        onBack: () => context.safePop(fallbackRoute: '/finance'),
        actions: [
          IconButton(
            icon: const Icon(
              CupertinoIcons.calendar,
              color: AppColors.appleBlue,
              size: 21,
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
            tooltip: 'Filter dates',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: AppSearchBar(
              hintText: 'Search transactions...',
              onChanged: (query) => notifier.setSearch(query),
              onFilterTap: () {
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
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.brandRose,
              onRefresh: () => notifier.refresh(),
              child: state.isInitialLoading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: AppSkeletonLoader(),
                    )
                  : state.failure != null
                  ? AppErrorState(
                      errorMessage: state.failure!.message,
                      onRetry: () => notifier.refresh(),
                    )
                  : state.items.isEmpty
                  ? AppEmptyState(
                      title: 'No transactions found',
                      onRetry: () => notifier.refresh(),
                    )
                  : ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(0, 6, 0, 108),
                      itemCount:
                          state.items.length + (state.isLoadingMore ? 1 : 0),
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        if (index >= state.items.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: CupertinoActivityIndicator(),
                            ),
                          );
                        }
                        return _buildTransactionCard(
                          context,
                          state.items[index],
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
