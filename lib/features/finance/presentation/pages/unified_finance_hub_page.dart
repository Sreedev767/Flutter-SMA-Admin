import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/safe_navigation.dart';

import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design_system/components/ios_g2_card.dart';
import '../../../../core/design_system/foundation/colors/app_colors.dart';
import '../../../../core/design_system/foundation/shapes/app_shapes.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../application/finance_notifier.dart';
import '../../application/finance_state.dart';
import '../widgets/embedded_reports_section.dart';
import '../widgets/expenses_section.dart';
import '../widgets/pnl_overview_section.dart';
import '../widgets/rent_dues_section.dart';

/// Ultra-premium Apple HIG Unified Finance & Reports Hub (`/finance`).
///
/// Houses 4 crisp iOS G2 segmented sections:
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeNotifierProvider);
    final notifier = ref.read(financeNotifierProvider.notifier);
    final activePropertyId = ref.watch(activePropertyIdProvider) ?? 0;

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

    final headerSurface = isDark ? AppColors.darkSurface : Colors.white;
    final headerBorder = isDark
        ? AppColors.darkSeparator
        : const Color(0xFFE2E8F0);

    return ConnectivityGuard(
      child: Scaffold(
        backgroundColor: canvasBg,
        body: Column(
          children: [
            Container(
              color: headerSurface,
              height: MediaQuery.of(context).padding.top,
            ),
            Expanded(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  CupertinoSliverRefreshControl(
                    onRefresh: () => notifier.loadFinanceHub(
                      propertyId: activePropertyId > 0
                          ? activePropertyId
                          : state.propertyId,
                      isRefresh: true,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      decoration: BoxDecoration(
                        color: headerSurface,
                        border: Border(
                          bottom: BorderSide(color: headerBorder, width: 1),
                        ),
                      ),
                      child: Row(
                        children: [
                          if (context.safeCanPop()) ...[
                            GestureDetector(
                              onTap: () =>
                                  context.safePop(fallbackRoute: '/dashboard'),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.darkElevatedSurface
                                      : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: headerBorder),
                                ),
                                child: Icon(
                                  CupertinoIcons.chevron_back,
                                  color: textPrimary,
                                  size: 18,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Finance',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.6,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${state.propertyName} · Live Ledger & Reports',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PermissionGate(
                            menuKey: 'assets.payments',
                            action: PermissionActionType.create,
                            hideWhenLocked: true,
                            child: _HeaderActionPill(
                              icon: CupertinoIcons.add,
                              label: 'Expense',
                              onTap: () {
                                HapticFeedback.lightImpact();
                                showAddExpenseSheet(context: context);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [

                      // 4-Section iOS G2 Segmented Control
                      _FinanceSegmentedSwitcher(
                        activeSegment: state.activeSegment,
                        pendingCount: state.pendingRents.length,
                        onSelected: (segment) {
                          HapticFeedback.selectionClick();
                          notifier.selectSegment(segment);
                        },
                      ),

                      if (state.infoMessage != null) ...[
                        const SizedBox(height: 12),
                        _InlineFeedbackBanner(
                          message: state.infoMessage!,
                          isError: false,
                          onDismiss: notifier.clearMessages,
                        ),
                      ],
                      if (state.errorMessage != null) ...[
                        const SizedBox(height: 12),
                        _InlineFeedbackBanner(
                          message: state.errorMessage!,
                          isError: true,
                          onDismiss: notifier.clearMessages,
                        ),
                      ],

                      const SizedBox(height: 16),

                      if (state.isLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: CupertinoActivityIndicator(radius: 14),
                          ),
                        )
                      else
                        switch (state.activeSegment) {
                          FinanceHubSegment.overview => PnlOverviewSection(
                            state: state,
                            onGoToRentDues: () => notifier.selectSegment(
                              FinanceHubSegment.rentAndDues,
                            ),
                          ),
                          FinanceHubSegment.rentAndDues => RentDuesSection(
                            state: state,
                          ),
                          FinanceHubSegment.expenses => ExpensesSection(
                            state: state,
                            onCategorySelected: notifier.selectExpenseCategory,
                          ),
                          FinanceHubSegment.reports =>
                            const EmbeddedReportsSection(),
                        },

                      const SizedBox(height: 108),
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

class _HeaderActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HeaderActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: ShapeDecoration(
          color: AppColors.brandRose.withValues(alpha: isDark ? 0.22 : 0.12),
          shape: SmoothRectangleBorder(
            borderRadius: AppShapes.chipBorderRadius,
            side: BorderSide(
              color: AppColors.brandRose.withValues(alpha: 0.35),
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: AppColors.brandRose),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.brandRose,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final containerBg = isDark
        ? AppColors.darkSurface
        : const Color(0xFFE5E5EA);
    final activeBg = isDark
        ? AppColors.darkElevatedSurface
        : AppColors.lightSurface;
    final activeFg = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final inactiveFg = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: ShapeDecoration(
        color: containerBg,
        shape: SmoothRectangleBorder(
          borderRadius: AppShapes.smoothRadius(16),
        ),
      ),
      child: Row(
        children: [
          for (final segment in FinanceHubSegment.values)
            Expanded(
              child: GestureDetector(
                key: Key('finance_segment_${segment.name}'),
                onTap: () => onSelected(segment),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    vertical: 9,
                    horizontal: 4,
                  ),
                  decoration: ShapeDecoration(
                    color: activeSegment == segment
                        ? activeBg
                        : Colors.transparent,
                    shape: SmoothRectangleBorder(
                      borderRadius: AppShapes.smoothRadius(12),
                    ),
                    shadows: activeSegment == segment && !isDark
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 6,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          segment.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: activeSegment == segment
                                ? FontWeight.w700
                                : FontWeight.w500,
                            letterSpacing: -0.2,
                            color: activeSegment == segment
                                ? activeFg
                                : inactiveFg,
                          ),
                        ),
                      ),
                      if (segment == FinanceHubSegment.rentAndDues &&
                          pendingCount > 0) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandRose,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$pendingCount',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isError ? AppColors.appleRed : AppColors.appleGreen;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;

    return IosG2Card(
      borderColor: accent.withValues(alpha: 0.4),
      backgroundColor: accent.withValues(alpha: isDark ? 0.16 : 0.08),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Icon(
            isError
                ? CupertinoIcons.exclamationmark_circle_fill
                : CupertinoIcons.checkmark_circle_fill,
            size: 18,
            color: accent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textPrimary,
              ),
            ),
          ),
          GestureDetector(
            onTap: onDismiss,
            child: Icon(
              CupertinoIcons.xmark,
              size: 15,
              color: textPrimary.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
