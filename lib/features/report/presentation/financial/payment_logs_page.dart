import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design/design.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../application/providers/report_providers.dart';
import '../../domain/entities/payment_log.dart';
import '../widgets/date_range_picker_bottom_sheet.dart';
import '../widgets/report_empty_state.dart';
import '../widgets/report_error_state.dart';
import '../widgets/report_search_bar.dart';
import '../widgets/report_skeleton_loader.dart';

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
    if (!_scrollController.hasClients) return;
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

  DormInStatus _resolveStatus(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'success':
      case 'completed':
        return DormInStatus.paid;
      case 'pending':
        return DormInStatus.due;
      case 'failed':
      case 'cancelled':
      case 'reversed':
        return DormInStatus.overdue;
      default:
        return DormInStatus.maintenance;
    }
  }

  Widget _buildTransactionCard(BuildContext context, PaymentLog log) {
    final c = context.designColors;
    final t = context.designText;

    return AppCard(
      padding: DesignSpacing.insetCard,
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
                    style: t.caption.copyWith(color: c.textSecondary).tabular,
                  ),
                  const SizedBox(height: DesignSpacing.s4),
                ],
                Wrap(
                  spacing: DesignSpacing.s4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '#${log.paymentLogId}',
                      style: t.bodyStrong
                          .copyWith(color: c.textPrimary)
                          .tabular,
                    ),
                    if (log.bookingId != null)
                      Text(
                        '/ Booking #${log.bookingId}',
                        style: t.caption
                            .copyWith(color: c.textSecondary)
                            .tabular,
                      ),
                  ],
                ),
                if ((log.paymentMode != null &&
                        log.paymentMode!.trim().isNotEmpty) ||
                    (log.transactionRef != null &&
                        log.transactionRef!.trim().isNotEmpty)) ...[
                  const SizedBox(height: DesignSpacing.s4),
                  Text(
                    [
                      if (log.paymentMode != null &&
                          log.paymentMode!.trim().isNotEmpty)
                        log.paymentMode!.trim(),
                      if (log.transactionRef != null &&
                          log.transactionRef!.trim().isNotEmpty)
                        'Ref: ${log.transactionRef!.trim()}',
                    ].join(' / '),
                    style: t.caption.copyWith(color: c.textSecondary),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: DesignSpacing.s12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                CurrencyFormatter.format(log.amount),
                style: t.moneyBody.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: DesignSpacing.s8),
              StatusChip(
                status: _resolveStatus(log.paymentStatus),
                label: log.paymentStatus.toUpperCase(),
                compact: true,
                showDot: false,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final state = ref.watch(paymentLogsNotifierProvider);
    final notifier = ref.read(paymentLogsNotifierProvider.notifier);
    final permissionsAsync = ref.watch(permissionsProvider);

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
          title: 'Payment Logs',
          subtitle: 'Audit Transaction History',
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
                icon: Icon(
                  CupertinoIcons.calendar,
                  color: c.info.foreground,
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
            ),
          ],
        ),
        body: permissionsAsync.hasError
            ? MaxWidthContainer.data(
                padding: const EdgeInsets.all(DesignSpacing.s16),
                child: PermissionDeniedState(
                  title: 'Access Restricted',
                  message:
                      'Unable to verify your permissions for Payment Logs.',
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
                      color: c.brandPrimary,
                      onRefresh: () => notifier.refresh(),
                      child: state.isInitialLoading
                          ? const SingleChildScrollView(
                              physics: AlwaysScrollableScrollPhysics(),
                              child: MaxWidthContainer.data(
                                padding: EdgeInsets.symmetric(
                                  horizontal: DesignSpacing.s16,
                                  vertical: DesignSpacing.s12,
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
                                  title: 'No transactions found',
                                  onRetry: () => notifier.refresh(),
                                ),
                              ),
                            )
                          : ListView.separated(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                0,
                                DesignSpacing.s8,
                                0,
                                108,
                              ),
                              itemCount:
                                  state.items.length +
                                  (state.isLoadingMore ? 1 : 0),
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: DesignSpacing.s12),
                              itemBuilder: (context, index) {
                                if (index >= state.items.length) {
                                  return const Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: DesignSpacing.s12,
                                      ),
                                      child: CupertinoActivityIndicator(),
                                    ),
                                  );
                                }
                                return MaxWidthContainer.data(
                                  child: _buildTransactionCard(
                                    context,
                                    state.items[index],
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
