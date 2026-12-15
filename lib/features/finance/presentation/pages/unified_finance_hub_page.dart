import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design/design.dart';
import '../../../../core/router/safe_navigation.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../application/finance_notifier.dart';
import '../../application/finance_state.dart';
import '../widgets/embedded_reports_section.dart';
import '../widgets/expenses_section.dart';
import '../widgets/pnl_overview_section.dart';
import '../widgets/rent_dues_section.dart';

/// Canonical Unified Finance & Reports Hub (`/finance`).
///
/// Houses 4 segmented sections:
/// - `Overview`: Gated P&L Hero + Interactive `fl_chart` + Immutable Ledger
/// - `Rent & Dues`: Pending/Overdue rents + 1-Tap WhatsApp Reminders + Mark Paid
/// - `Expenses`: Filterable Quick Expense Logger with Offline Queue support
/// - `Reports`: All 8 Reports embedded seamlessly (zero standalone Reports tab)
class UnifiedFinanceHubPage extends ConsumerStatefulWidget {
  final String? initialTab;

  const UnifiedFinanceHubPage({super.key, this.initialTab});

  @override
  ConsumerState<UnifiedFinanceHubPage> createState() =>
      _UnifiedFinanceHubPageState();
}

class _UnifiedFinanceHubPageState extends ConsumerState<UnifiedFinanceHubPage> {
  static FinanceHubSegment? _parseTab(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    return switch (normalized) {
      'overview' || 'pnl' => FinanceHubSegment.overview,
      'dues' || 'rent' || 'rent_dues' => FinanceHubSegment.rentAndDues,
      'expenses' || 'expense' => FinanceHubSegment.expenses,
      'reports' || 'report' => FinanceHubSegment.reports,
      _ => null,
    };
  }

  void _applyTabFromRoute(String? tab) {
    final segment = _parseTab(tab);
    if (segment == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(financeNotifierProvider.notifier).selectSegment(segment);
    });
  }

  @override
  void initState() {
    super.initState();
    _applyTabFromRoute(widget.initialTab);
  }

  @override
  void didUpdateWidget(covariant UnifiedFinanceHubPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _applyTabFromRoute(widget.initialTab);
    }
  }

  Future<void> _refresh() {
    final state = ref.read(financeNotifierProvider);
    final activePropertyId = ref.read(activePropertyIdProvider) ?? 0;
    return ref
        .read(financeNotifierProvider.notifier)
        .loadFinanceHub(
          propertyId: activePropertyId > 0
              ? activePropertyId
              : state.propertyId,
          isRefresh: true,
        );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final state = ref.watch(financeNotifierProvider);
    final notifier = ref.read(financeNotifierProvider.notifier);
    final permissionsAsync = ref.watch(permissionsProvider);

    final hasNoLoadedData =
        state.transactions.isEmpty &&
        state.pendingRents.isEmpty &&
        state.allExpenses.isEmpty;

    return ConnectivityGuard(
      customSkeleton: SingleChildScrollView(
        child: MaxWidthContainer.data(
          padding: const EdgeInsets.all(DesignSpacing.s16),
          child: Column(
            children: [
              OfflineState(onRetry: _refresh),
              const SizedBox(height: DesignSpacing.s16),
              const SkeletonPulseScope(
                child: Column(
                  children: [
                    SkeletonLoader.card(lines: 3),
                    SizedBox(height: DesignSpacing.s12),
                    SkeletonLoader.card(lines: 3),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: c.background,
        body: Column(
          children: [
            TopLevelHeader(
              title: 'Finance',
              subtitle: '${state.propertyName} · Live Ledger & Reports',
              leading: context.safeCanPop()
                  ? Semantics(
                      button: true,
                      label: 'Back',
                      child: IconButton(
                        tooltip: 'Back',
                        constraints: const BoxConstraints(
                          minWidth: DesignSpacing.minTouchTarget,
                          minHeight: DesignSpacing.minTouchTarget,
                        ),
                        onPressed: () =>
                            context.safePop(fallbackRoute: '/dashboard'),
                        icon: Icon(
                          CupertinoIcons.chevron_back,
                          color: c.textPrimary,
                          size: 20,
                        ),
                      ),
                    )
                  : null,
              actions: [
                PermissionGate(
                  menuKey: 'assets.payments',
                  action: PermissionActionType.create,
                  hideWhenLocked: true,
                  child: AppButton(
                    label: 'Expense',
                    leadingIcon: CupertinoIcons.add,
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.compact,
                    onPressed: () {
                      showAddExpenseSheet(context: context);
                    },
                  ),
                ),
              ],
            ),
            Expanded(
              child: permissionsAsync.hasError
                  ? MaxWidthContainer.data(
                      padding: const EdgeInsets.all(DesignSpacing.s16),
                      child: PermissionDeniedState(
                        title: 'Access Restricted',
                        message:
                            'Unable to verify your permissions for Finance & Reports. Please refresh and try again.',
                        onRetry: () => ref.invalidate(permissionsProvider),
                      ),
                    )
                  : CustomScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      slivers: [
                        CupertinoSliverRefreshControl(onRefresh: _refresh),
                        SliverToBoxAdapter(
                          child: MaxWidthContainer.data(
                            padding: const EdgeInsets.fromLTRB(
                              DesignSpacing.s16,
                              DesignSpacing.s12,
                              DesignSpacing.s16,
                              108,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // 4-Section Segmented Control
                                _FinanceSegmentedSwitcher(
                                  activeSegment: state.activeSegment,
                                  pendingCount: state.pendingRents.length,
                                  onSelected: (segment) {
                                    HapticFeedback.selectionClick();
                                    notifier.selectSegment(segment);
                                  },
                                ),

                                if (state.infoMessage != null) ...[
                                  const SizedBox(height: DesignSpacing.s12),
                                  _InlineFeedbackBanner(
                                    message: state.infoMessage!,
                                    isError: false,
                                    onDismiss: notifier.clearMessages,
                                  ),
                                ],
                                if (state.errorMessage != null &&
                                    !hasNoLoadedData) ...[
                                  const SizedBox(height: DesignSpacing.s12),
                                  _InlineFeedbackBanner(
                                    message: state.errorMessage!,
                                    isError: true,
                                    onDismiss: notifier.clearMessages,
                                  ),
                                ],

                                const SizedBox(height: DesignSpacing.s16),

                                if (state.isLoading)
                                  const SkeletonPulseScope(
                                    child: Column(
                                      children: [
                                        SkeletonLoader.card(lines: 4),
                                        SizedBox(height: DesignSpacing.s12),
                                        SkeletonLoader.card(lines: 3),
                                        SizedBox(height: DesignSpacing.s12),
                                        SkeletonLoader.card(lines: 3),
                                      ],
                                    ),
                                  )
                                else if (state.errorMessage != null &&
                                    hasNoLoadedData &&
                                    state.activeSegment !=
                                        FinanceHubSegment.reports)
                                  ErrorState(
                                    title: 'Could not load finance data',
                                    message: state.errorMessage!,
                                    onRetry: _refresh,
                                  )
                                else
                                  switch (state.activeSegment) {
                                    FinanceHubSegment.overview =>
                                      PnlOverviewSection(
                                        state: state,
                                        onGoToRentDues: () =>
                                            notifier.selectSegment(
                                              FinanceHubSegment.rentAndDues,
                                            ),
                                      ),
                                    FinanceHubSegment.rentAndDues =>
                                      RentDuesSection(state: state),
                                    FinanceHubSegment.expenses =>
                                      ExpensesSection(
                                        state: state,
                                        onCategorySelected:
                                            notifier.selectExpenseCategory,
                                      ),
                                    FinanceHubSegment.reports =>
                                      const EmbeddedReportsSection(),
                                  },
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FinanceSegmentedSwitcher extends StatelessWidget {
  final FinanceHubSegment activeSegment;
  final int pendingCount;
  final ValueChanged<FinanceHubSegment> onSelected;

  const _FinanceSegmentedSwitcher({
    required this.activeSegment,
    required this.pendingCount,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final containerBg = c.isDark ? c.surface : c.divider;

    return Container(
      padding: const EdgeInsets.all(DesignSpacing.s4),
      decoration: DesignRadii.decoration(
        color: containerBg,
        radius: DesignRadii.tile,
        borderColor: c.isDark ? c.divider : null,
      ),
      child: Row(
        children: [
          for (final segment in FinanceHubSegment.values)
            Expanded(
              child: Semantics(
                button: true,
                selected: activeSegment == segment,
                label: segment.label,
                child: Material(
                  key: Key('finance_segment_${segment.name}'),
                  type: MaterialType.transparency,
                  borderRadius: DesignRadii.chipBorderRadius,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    borderRadius: DesignRadii.chipBorderRadius,
                    hoverColor: c.interactiveHover,
                    onTap: () => onSelected(segment),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: DesignSpacing.minTouchTarget,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: DesignSpacing.s8,
                          horizontal: DesignSpacing.s4,
                        ),
                        decoration: activeSegment == segment
                            ? DesignRadii.decoration(
                                color: c.isDark ? c.surfaceElevated : c.surface,
                                radius: DesignRadii.chip,
                                shadows: DesignElevation.sm(isDark: c.isDark),
                              )
                            : null,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                segment.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.caption.copyWith(
                                  fontWeight: activeSegment == segment
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: activeSegment == segment
                                      ? c.textPrimary
                                      : c.textSecondary,
                                ),
                              ),
                            ),
                            if (segment == FinanceHubSegment.rentAndDues &&
                                pendingCount > 0) ...[
                              const SizedBox(width: DesignSpacing.s4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: c.brandPrimary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$pendingCount',
                                  style: t.caption
                                      .copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: c.onBrand,
                                      )
                                      .tabular,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InlineFeedbackBanner extends StatelessWidget {
  final String message;
  final bool isError;
  final VoidCallback onDismiss;

  const _InlineFeedbackBanner({
    required this.message,
    required this.isError,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final tone = isError ? c.danger : c.success;

    return AppCard(
      borderColor: tone.border,
      backgroundColor: tone.background,
      padding: const EdgeInsets.symmetric(
        horizontal: DesignSpacing.s12,
        vertical: DesignSpacing.s8,
      ),
      child: Row(
        children: [
          Icon(
            isError
                ? CupertinoIcons.exclamationmark_circle_fill
                : CupertinoIcons.checkmark_circle_fill,
            size: 18,
            color: tone.foreground,
          ),
          const SizedBox(width: DesignSpacing.s12),
          Expanded(
            child: Text(
              message,
              style: t.labelCompact.copyWith(color: c.textPrimary),
            ),
          ),
          IconButton(
            tooltip: 'Dismiss',
            constraints: const BoxConstraints(
              minWidth: DesignSpacing.minTouchTarget,
              minHeight: DesignSpacing.minTouchTarget,
            ),
            onPressed: onDismiss,
            icon: Icon(CupertinoIcons.xmark, size: 16, color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
