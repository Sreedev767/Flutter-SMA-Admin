import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design/design.dart';
import '../../core/router/route_policy.dart';
import '../../core/security/permissions/permissions_provider.dart';
import '../../core/security/permissions/user_permissions_model.dart';
import '../../features/account/presentation/pages/account_page.dart';
import '../../features/account/presentation/pages/edit_profile_page.dart';
import '../../features/account/presentation/pages/settings_page.dart';
import '../../features/authentication/application/auth_notifier.dart';
import '../../features/authentication/application/auth_state.dart';
import '../../features/authentication/presentation/pages/forgot_password_page.dart';
import '../../features/authentication/presentation/pages/login_page.dart';
import '../../features/authentication/presentation/pages/maintenance_page.dart';
import '../../features/authentication/presentation/pages/reset_password_page.dart';
import '../../features/authentication/presentation/pages/session_lock_page.dart';
import '../../features/authentication/presentation/pages/splash_page.dart';
import '../../features/bookings/presentation/pages/booking_details_page.dart';
import '../../features/bookings/presentation/pages/bookings_page.dart';
import '../../features/bookings/presentation/pages/check_in_wizard_page.dart';
import '../../features/dashboard/application/dashboard_notifier.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/dashboard/presentation/widgets/navigation/floating_bottom_nav.dart';
import '../../features/occupant_portal/presentation/pages/occupant_pwa_portal_page.dart';
import '../../features/operations/presentation/pages/master_portfolio_page.dart';
import '../../features/operations/presentation/pages/operations_hub_page.dart';
import '../../features/operations/presentation/pages/owner_payouts_page.dart';
import '../../features/operations/presentation/pages/premium_ai_hub_page.dart';
import '../../features/operations/presentation/pages/priority_notifications_page.dart';
import '../../features/properties/presentation/pages/properties_page.dart';
import '../../features/residents/presentation/pages/residents_hub_page.dart';
import '../../features/rooms/presentation/pages/manage_rooms_beds_page.dart';
import '../../features/rooms/presentation/pages/room_details_page.dart';
import '../../features/rooms/presentation/pages/visual_bed_map_page.dart';
import '../../features/report/presentation/financial/misc_expenses_page.dart';
import '../../features/report/presentation/financial/outstanding_advance_page.dart';
import '../../features/report/presentation/financial/payment_logs_page.dart';
import '../../features/report/presentation/financial/revenue_report_page.dart';
import '../../features/report/presentation/guest/occupants_report_page.dart';
import '../../features/report/presentation/guest/security_deposit_report_page.dart';
import '../../features/report/presentation/operational/active_bookings_page.dart';
import '../../features/report/presentation/operational/daily_checkin_checkout_page.dart';
import '../../features/report/presentation/finance_dashboard/finance_dashboard_page.dart';
import '../../features/staff/domain/entities/staff_member.dart';
import '../../features/staff/presentation/pages/staff_attendance_page.dart';
import '../../features/staff/presentation/pages/staff_details_page.dart';
import '../../features/staff/presentation/pages/staff_directory_page.dart';
import '../../features/staff/presentation/pages/staff_form_page.dart';
import '../../features/staff/presentation/pages/staff_permissions_page.dart';
import '../../features/staff/presentation/pages/staff_salary_page.dart';
import '../../features/staff/presentation/pages/staff_tasks_page.dart';
import '../../features/staff/presentation/widgets/staff_route_loader.dart';

class RouterNotifier extends ChangeNotifier {
  RouterNotifier(Ref ref) {
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      notifyListeners();
    });
    ref.listen<AsyncValue<UserPermissionsSummary?>>(
      permissionsProvider,
      (previous, next) {
        notifyListeners();
      },
    );
    ref.listen<int?>(activePropertyIdProvider, (previous, next) {
      if (previous != next) {
        notifyListeners();
      }
    });
  }
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  return RouterNotifier(ref);
});

class _AdminPersistentShell extends ConsumerWidget {
  final GoRouterState routerState;
  final Widget child;

  const _AdminPersistentShell({required this.routerState, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final permissionsAsync = ref.watch(permissionsProvider);
    final permissions = permissionsAsync.valueOrNull;
    final activeProperty = ref.watch(activePropertyProvider);
    final activePropertyType = ref.watch(activePropertyTypeProvider);
    final dashboardRole = ref.watch(
      dashboardNotifierProvider.select((s) => s.workspaceContext.role),
    );
    final activeRole = resolveUserRole(authState.user, fallback: dashboardRole);

    final accessDecision = RoutePolicy.evaluate(
      uri: routerState.uri,
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
      extra: routerState.extra,
    );

    final roleLabel = authState.user.role.trim().isNotEmpty
        ? authState.user.role.trim()
        : ((permissions?.isOwner ?? false) ? 'Admin' : 'Staff');

    final Widget gatedBody = switch (accessDecision.kind) {
      RouteAccessKind.allow => child,
      RouteAccessKind.checkingAccess || RouteAccessKind.redirect =>
        _RouteCheckingAccessView(
          message: accessDecision.reason ?? 'Checking access permissions...',
          onRetry: () => ref.invalidate(permissionsProvider),
        ),
      RouteAccessKind.accessDenied => _RouteAccessDeniedView(
        message:
            accessDecision.reason ??
            'Unable to verify access permissions for this screen.',
        canRetry: accessDecision.canRetry,
        onRetry: () => ref.invalidate(permissionsProvider),
        onBackToDashboard: () => context.go('/dashboard'),
      ),
    };

    return CustomFloatingBottomNav(
      currentUri: routerState.uri,
      authState: authState,
      permissionsAsync: permissionsAsync,
      role: activeRole,
      propertyType: activePropertyType,
      permissions: permissions,
      activeProperty: activeProperty,
      userRoleLabel: roleLabel,
      onNavigateRoute: (route) => context.go(route),
      body: gatedBody,
    );
  }
}

class _RouteCheckingAccessView extends StatefulWidget {
  final String message;
  final VoidCallback? onRetry;

  const _RouteCheckingAccessView({
    required this.message,
    this.onRetry,
  });

  @override
  State<_RouteCheckingAccessView> createState() =>
      _RouteCheckingAccessViewState();
}

class _RouteCheckingAccessViewState extends State<_RouteCheckingAccessView> {
  Timer? _wakeupTimer;
  bool _showServerWakingUp = false;

  @override
  void initState() {
    super.initState();
    _wakeupTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() => _showServerWakingUp = true);
      }
    });
  }

  @override
  void dispose() {
    _wakeupTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final displayMessage = _showServerWakingUp
        ? 'Server is waking up…'
        : widget.message;

    return Scaffold(
      backgroundColor: c.background,
      body: Center(
        child: MaxWidthContainer.form(
          padding: const EdgeInsets.all(DesignSpacing.s24),
          child: Semantics(
            liveRegion: true,
            label: displayMessage,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoActivityIndicator(
                  radius: 14,
                  color: c.textSecondary,
                ),
                const SizedBox(height: DesignSpacing.s16),
                Text(
                  displayMessage,
                  key: const Key('route_checking_access_text'),
                  textAlign: TextAlign.center,
                  style: t.bodyStrong.copyWith(color: c.textSecondary),
                ),
                if (_showServerWakingUp) ...[
                  const SizedBox(height: DesignSpacing.s8),
                  Text(
                    'DormIn servers may take 30–60 seconds on first load. Your workspace will open automatically.',
                    textAlign: TextAlign.center,
                    style: t.caption.copyWith(color: c.textSecondary),
                  ),
                  if (widget.onRetry != null) ...[
                    const SizedBox(height: DesignSpacing.s16),
                    AppButton(
                      label: 'Retry Now',
                      size: AppButtonSize.compact,
                      variant: AppButtonVariant.secondary,
                      leadingIcon: CupertinoIcons.refresh,
                      onPressed: () {
                        setState(() => _showServerWakingUp = false);
                        _wakeupTimer?.cancel();
                        _wakeupTimer = Timer(const Duration(seconds: 5), () {
                          if (mounted) {
                            setState(() => _showServerWakingUp = true);
                          }
                        });
                        widget.onRetry?.call();
                      },
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteAccessDeniedView extends StatelessWidget {
  final String message;
  final bool canRetry;
  final VoidCallback onRetry;
  final VoidCallback onBackToDashboard;

  const _RouteAccessDeniedView({
    required this.message,
    required this.canRetry,
    required this.onRetry,
    required this.onBackToDashboard,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Scaffold(
      backgroundColor: c.background,
      body: Center(
        child: MaxWidthContainer.form(
          padding: const EdgeInsets.all(DesignSpacing.s24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Semantics(
              container: true,
              label: 'Access Denied. $message',
              child: AppCard(
                borderColor: c.danger.border,
                padding: const EdgeInsets.all(DesignSpacing.s24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: DesignRadii.decoration(
                          color: c.danger.background,
                          radius: DesignRadii.tile,
                          borderColor: c.danger.border,
                        ),
                        child: Icon(
                          CupertinoIcons.lock_shield_fill,
                          size: 28,
                          color: c.danger.accent,
                        ),
                      ),
                    ),
                    const SizedBox(height: DesignSpacing.s16),
                    Text(
                      'Access Denied',
                      key: const Key('route_access_denied_title'),
                      textAlign: TextAlign.center,
                      style: t.title.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: DesignSpacing.s8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: t.body.copyWith(color: c.textSecondary),
                    ),
                    const SizedBox(height: DesignSpacing.s20),
                    if (canRetry) ...[
                      AppButton(
                        key: const Key('route_access_retry_button'),
                        label: 'Retry Access Check',
                        leadingIcon: CupertinoIcons.refresh,
                        expand: true,
                        onPressed: onRetry,
                      ),
                      const SizedBox(height: DesignSpacing.s12),
                    ],
                    AppButton(
                      key: const Key('route_access_dashboard_button'),
                      label: 'Go to Dashboard',
                      variant: AppButtonVariant.secondary,
                      expand: true,
                      onPressed: onBackToDashboard,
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
}

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    routes: [
      GoRoute(
        path: '/',
        redirect: (_, _) => '/splash',
      ),
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/maintenance',
        name: 'maintenance',
        builder: (context, state) => const MaintenancePage(),
      ),
      GoRoute(
        path: '/lock',
        name: 'lock',
        builder: (context, state) => const SessionLockPage(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/reset-password',
        name: 'reset-password',
        builder: (context, state) {
          final email = state.extra as String? ?? '';
          return ResetPasswordPage(initialEmail: email);
        },
      ),
      GoRoute(
        path: '/occupant',
        name: 'occupant-pwa-portal',
        builder: (context, state) {
          final propId = int.tryParse(
            state.uri.queryParameters['property'] ?? '',
          );
          return OccupantPwaPortalPage(scannedPropertyId: propId);
        },
      ),
      ShellRoute(
        builder: (context, state, child) {
          return _AdminPersistentShell(routerState: state, child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: '/rooms',
            name: 'rooms',
            redirect: (_, state) {
              final params = Map<String, String>.from(
                state.uri.queryParameters,
              );
              params['view'] = 'board';
              return Uri(path: '/bookings', queryParameters: params).toString();
            },
          ),
          GoRoute(
            path: '/rooms/:roomId',
            name: 'room-details',
            builder: (context, state) {
              final roomId =
                  int.tryParse(state.pathParameters['roomId'] ?? '') ?? 0;
              return RoomDetailsPage(roomId: roomId);
            },
          ),
          GoRoute(
            path: '/properties',
            name: 'properties',
            builder: (context, state) => const PropertiesPage(),
          ),
          GoRoute(
            path: '/properties/:propertyId/rooms',
            name: 'property-rooms-manage',
            builder: (context, state) {
              final propertyId =
                  int.tryParse(state.pathParameters['propertyId'] ?? '') ?? 0;
              return ManageRoomsBedsPage(propertyId: propertyId);
            },
          ),
          GoRoute(
            path: '/residents',
            name: 'residents',
            redirect: (_, state) {
              final action =
                  (state.uri.queryParameters['action'] ?? '').trim().toLowerCase();
              if (action == 'admit') {
                final params = <String, String>{
                  if ((state.uri.queryParameters['roomId'] ?? '').isNotEmpty)
                    'roomId': state.uri.queryParameters['roomId']!,
                  if ((state.uri.queryParameters['bedId'] ?? '').isNotEmpty)
                    'bedId': state.uri.queryParameters['bedId']!,
                };
                return Uri(
                  path: '/bookings/check-in',
                  queryParameters: params.isEmpty ? null : params,
                ).toString();
              }
              return null;
            },
            builder: (context, state) {
              final action = state.uri.queryParameters['action'];
              final filter = state.uri.queryParameters['filter'];
              final roomId = int.tryParse(
                state.uri.queryParameters['roomId'] ?? '',
              );
              final bedId = int.tryParse(
                state.uri.queryParameters['bedId'] ?? '',
              );
              return ResidentsHubPage(
                initialAction: action,
                initialFilter: filter,
                preselectedRoomId: roomId,
                preselectedBedId: bedId,
              );
            },
          ),
          GoRoute(
            path: '/bookings',
            name: 'bookings',
            redirect: (_, state) {
              final action =
                  (state.uri.queryParameters['action'] ?? '').trim().toLowerCase();
              if (action == 'new' || action == 'checkin') {
                final params = <String, String>{
                  if ((state.uri.queryParameters['roomId'] ?? '').isNotEmpty)
                    'roomId': state.uri.queryParameters['roomId']!,
                  if ((state.uri.queryParameters['bedId'] ?? '').isNotEmpty)
                    'bedId': state.uri.queryParameters['bedId']!,
                };
                return Uri(
                  path: '/bookings/check-in',
                  queryParameters: params.isEmpty ? null : params,
                ).toString();
              }
              return null;
            },
            builder: (context, state) {
              final roomId = int.tryParse(
                state.uri.queryParameters['roomId'] ?? '',
              );
              final bedId = int.tryParse(
                state.uri.queryParameters['bedId'] ?? '',
              );
              final action = state.uri.queryParameters['action'];
              final viewParam = state.uri.queryParameters['view'];
              final filterParam = state.uri.queryParameters['filter'];
              final propertyType = ref.read(activePropertyTypeProvider);
              final resolvedView = BookingsRouteView.resolve(
                rawView: viewParam,
                propertyType: propertyType,
                action: action,
                filter: filterParam,
                roomId: roomId,
                bedId: bedId,
              );
              if (resolvedView == BookingsRouteView.board) {
                return const VisualBedMapPage(showSegmentBar: true);
              }
              if (resolvedView == BookingsRouteView.residents) {
                return ResidentsHubPage(
                  initialFilter: filterParam,
                  showBackButton: false,
                  showSegmentBar: true,
                );
              }
              return BookingsPage(
                preselectedRoomId: roomId,
                preselectedBedId: bedId,
                initialAction: action,
                initialView: viewParam,
                initialFilter: filterParam,
                showSegmentBar: true,
              );
            },
          ),
          GoRoute(
            path: '/bookings/check-in',
            name: 'bookings-check-in',
            builder: (context, state) {
              final roomId = int.tryParse(
                state.uri.queryParameters['roomId'] ?? '',
              );
              final bedId = int.tryParse(
                state.uri.queryParameters['bedId'] ?? '',
              );
              return CheckInWizardPage(
                preselectedRoomId: roomId,
                preselectedBedId: bedId,
              );
            },
          ),
          GoRoute(
            path: '/bookings/:bookingId',
            name: 'booking-details',
            builder: (context, state) {
              final bookingId =
                  int.tryParse(state.pathParameters['bookingId'] ?? '') ?? 0;
              return BookingDetailsPage(bookingId: bookingId);
            },
          ),
          GoRoute(
            path: '/calendar',
            name: 'calendar',
            redirect: (_, _) => '/bookings',
          ),
          GoRoute(
            path: '/account',
            name: 'account',
            builder: (context, state) => const AccountPage(),
          ),
          GoRoute(
            path: '/operations',
            name: 'operations',
            builder: (context, state) => OperationsHubPage(
              initialTab: state.uri.queryParameters['tab'],
            ),
          ),
          GoRoute(
            path: '/operations/portfolio',
            name: 'operations-portfolio',
            builder: (context, state) => const MasterPortfolioPage(),
          ),
          GoRoute(
            path: '/operations/payouts',
            name: 'operations-payouts',
            builder: (context, state) => const OwnerPayoutsPage(),
          ),
          GoRoute(
            path: '/operations/ai-insights',
            name: 'operations-ai-insights',
            builder: (context, state) => const PremiumAiHubPage(),
          ),
          GoRoute(
            path: '/notifications',
            name: 'notifications',
            builder: (context, state) => const PriorityNotificationsPage(),
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const SettingsPage(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: const Offset(1.0, 0.0),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutCubic,
                            ),
                          ),
                      child: child,
                    );
                  },
              transitionDuration: const Duration(milliseconds: 300),
            ),
          ),
          GoRoute(
            path: '/edit-profile',
            name: 'edit-profile',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const EditProfilePage(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: const Offset(1.0, 0.0),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutCubic,
                            ),
                          ),
                      child: child,
                    );
                  },
              transitionDuration: const Duration(milliseconds: 300),
            ),
          ),
          GoRoute(
            path: '/finance',
            name: 'finance',
            builder: (context, state) => FinanceDashboardPage(
              initialTab: state.uri.queryParameters['tab'],
            ),
          ),
          GoRoute(
            path: '/reports',
            name: 'reports',
            redirect: (_, _) => '/finance?tab=reports',
          ),
          GoRoute(
            path: '/reports/payment-logs',
            name: 'payment-logs',
            builder: (context, state) => const PaymentLogsPage(),
          ),
          GoRoute(
            path: '/reports/revenue',
            name: 'revenue',
            builder: (context, state) => const RevenueReportPage(),
          ),
          GoRoute(
            path: '/reports/misc-expenses',
            name: 'misc-expenses',
            builder: (context, state) => const MiscExpensesPage(),
          ),
          GoRoute(
            path: '/reports/outstanding-advance',
            name: 'outstanding-advance',
            builder: (context, state) => const OutstandingAdvancePage(),
          ),
          GoRoute(
            path: '/reports/active-bookings',
            name: 'active-bookings',
            builder: (context, state) => const ActiveBookingsReportPage(),
          ),
          GoRoute(
            path: '/reports/checkin-checkout',
            name: 'checkin-checkout',
            builder: (context, state) => const DailyCheckinCheckoutPage(),
          ),
          GoRoute(
            path: '/reports/occupants',
            name: 'occupants',
            builder: (context, state) => const OccupantsReportPage(),
          ),
          GoRoute(
            path: '/reports/security-deposit',
            name: 'security-deposit',
            builder: (context, state) => const SecurityDepositReportPage(),
          ),
          GoRoute(
            path: '/staff',
            name: 'staff',
            builder: (context, state) => const StaffDirectoryPage(),
          ),
          GoRoute(
            path: '/staff/new',
            name: 'staff-new',
            builder: (context, state) => const StaffFormPage(),
          ),
          GoRoute(
            path: '/staff/add',
            name: 'staff-add-legacy',
            redirect: (_, state) {
              final extraStaff = state.extra as StaffMember?;
              if (extraStaff != null && extraStaff.staffId > 0) {
                return '/staff/${extraStaff.staffId}/edit';
              }
              return '/staff/new';
            },
          ),
          GoRoute(
            path: '/staff/tasks',
            name: 'staff-tasks',
            builder: (context, state) {
              final staff = state.extra as StaffMember?;
              return StaffTasksPage(staff: staff);
            },
          ),
          GoRoute(
            path: '/staff/salary',
            name: 'staff-salary',
            builder: (context, state) {
              final staff = state.extra as StaffMember?;
              return StaffSalaryPage(staff: staff);
            },
          ),
          // Legacy non-parameterized staff routes redirect cleanly (`BUG-22`).
          GoRoute(
            path: '/staff/details',
            name: 'staff-details-legacy',
            redirect: (_, state) {
              final extraStaff = state.extra as StaffMember?;
              if (extraStaff != null && extraStaff.staffId > 0) {
                return '/staff/${extraStaff.staffId}';
              }
              return '/staff';
            },
          ),
          GoRoute(
            path: '/staff/attendance',
            name: 'staff-attendance-legacy',
            redirect: (_, state) {
              final extraStaff = state.extra as StaffMember?;
              if (extraStaff != null && extraStaff.staffId > 0) {
                return '/staff/${extraStaff.staffId}/attendance';
              }
              return '/staff';
            },
          ),
          GoRoute(
            path: '/staff/permissions',
            name: 'staff-permissions-legacy',
            redirect: (_, state) {
              final extraStaff = state.extra as StaffMember?;
              if (extraStaff != null && extraStaff.staffId > 0) {
                return '/staff/${extraStaff.staffId}/permissions';
              }
              return '/staff';
            },
          ),
          // Canonical parameterized staff routes (`BUG-22`).
          GoRoute(
            path: '/staff/:staffId',
            name: 'staff-details',
            builder: (context, state) {
              final staffId =
                  int.tryParse(state.pathParameters['staffId'] ?? '') ?? 0;
              return StaffRouteLoader(
                staffId: staffId,
                initialStaff: state.extra as StaffMember?,
                builder: (staff) => StaffDetailsPage(staff: staff),
              );
            },
          ),
          GoRoute(
            path: '/staff/:staffId/edit',
            name: 'staff-edit',
            builder: (context, state) {
              final staffId =
                  int.tryParse(state.pathParameters['staffId'] ?? '') ?? 0;
              return StaffRouteLoader(
                staffId: staffId,
                initialStaff: state.extra as StaffMember?,
                builder: (staff) => StaffFormPage(existingStaff: staff),
              );
            },
          ),
          GoRoute(
            path: '/staff/:staffId/attendance',
            name: 'staff-attendance',
            builder: (context, state) {
              final staffId =
                  int.tryParse(state.pathParameters['staffId'] ?? '') ?? 0;
              return StaffRouteLoader(
                staffId: staffId,
                initialStaff: state.extra as StaffMember?,
                builder: (staff) => StaffAttendancePage(staff: staff),
              );
            },
          ),
          GoRoute(
            path: '/staff/:staffId/permissions',
            name: 'staff-permissions',
            builder: (context, state) {
              final staffId =
                  int.tryParse(state.pathParameters['staffId'] ?? '') ?? 0;
              return StaffRouteLoader(
                staffId: staffId,
                initialStaff: state.extra as StaffMember?,
                builder: (staff) => StaffPermissionsPage(staff: staff),
              );
            },
          ),
          GoRoute(
            path: '/staff/:staffId/salary',
            name: 'staff-member-salary',
            builder: (context, state) {
              final staffId =
                  int.tryParse(state.pathParameters['staffId'] ?? '') ?? 0;
              return StaffRouteLoader(
                staffId: staffId,
                initialStaff: state.extra as StaffMember?,
                builder: (staff) => StaffSalaryPage(staff: staff),
              );
            },
          ),
          GoRoute(
            path: '/staff/:staffId/tasks',
            name: 'staff-member-tasks',
            builder: (context, state) {
              final staffId =
                  int.tryParse(state.pathParameters['staffId'] ?? '') ?? 0;
              return StaffRouteLoader(
                staffId: staffId,
                initialStaff: state.extra as StaffMember?,
                builder: (staff) => StaffTasksPage(staff: staff),
              );
            },
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);
      final permissionsAsync = ref.read(permissionsProvider);
      final activeRole = resolveUserRole(
        authState.user,
        fallback: ref.read(dashboardNotifierProvider).workspaceContext.role,
      );

      final decision = RoutePolicy.evaluate(
        uri: state.uri,
        authState: authState,
        permissionsAsync: permissionsAsync,
        activeRole: activeRole,
        extra: state.extra,
      );

      if (decision.kind == RouteAccessKind.redirect) {
        return decision.redirectTo;
      }

      // Preserve the URL while `_AdminPersistentShell` renders a neutral
      // fail-closed loading (`checkingAccess`) or error/retry (`accessDenied`)
      // state; protected content is never mounted until `allow`.
      return null;
    },
    errorBuilder: (context, state) => _RouteAccessDeniedView(
      message: 'This route is not available or you do not have access.',
      canRetry: false,
      onRetry: () {},
      onBackToDashboard: () => context.go('/dashboard'),
    ),
  );
});
