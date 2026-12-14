import 'package:flutter/cupertino.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';

enum ReportCategory {
  financial('FINANCIAL REPORTS'),
  operational('OPERATIONAL REPORTS'),
  guest('GUEST REPORTS');

  final String title;
  const ReportCategory(this.title);
}

enum ReportType {
  revenueSummary,
  expenseReport,
  paymentLogs,
  outstandingAdvance,
  activeBookings,
  checkinCheckout,
  occupantsReport,
  securityDepositReport,
}

class ReportDefinition {
  final ReportType type;
  final String title;
  final String description;
  final IconData icon;
  final ReportCategory category;
  final String route;
  final List<RoleType> allowedRoles;
  final List<String> requiredMenuKeys;
  final bool supportsSearch;
  final bool supportsExport;
  final bool supportsPagination;
  final bool supportsSummary;

  const ReportDefinition({
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    required this.category,
    required this.route,
    this.allowedRoles = const [],
    this.requiredMenuKeys = const ['reports'],
    this.supportsSearch = true,
    this.supportsExport = true,
    this.supportsPagination = true,
    this.supportsSummary = true,
  });

  /// Describes static default visibility by [role] only (never authoritative
  /// over live RBAC).
  bool isVisibleFor(RoleType role) {
    if (allowedRoles.isEmpty) return false;
    return allowedRoles.contains(role);
  }

  /// Authoritative access check backed by live [UserPermissionsSummary] (`SEC-05`).
  ///
  /// Fails CLOSED when [livePermissions] is `null`. Live RBAC is strictly
  /// authoritative: role defaults in [allowedRoles] can never override a
  /// missing or revoked live permission.
  bool isAuthorizedFor(
    RoleType role, {
    required UserPermissionsSummary? livePermissions,
  }) {
    if (livePermissions == null) return false;
    if (livePermissions.isOwner) return true;

    final hasLiveMenuGrant = requiredMenuKeys.any(
      (key) => livePermissions.hasMenuPermission(
        key,
        action: PermissionActionType.view,
      ),
    );
    if (!hasLiveMenuGrant) return false;

    // PII-sensitive resident directory report requires explicit `assets.occupants`
    // permission unless the user holds a management/front-desk default role
    // with live `reports` delegated.
    if (type == ReportType.occupantsReport) {
      return livePermissions.hasMenuPermission(
            'assets.occupants',
            action: PermissionActionType.view,
          ) ||
          allowedRoles.contains(role);
    }

    return true;
  }
}

class ReportRegistry {
  static const List<ReportDefinition> definitions = [
    // Financial Reports
    ReportDefinition(
      type: ReportType.revenueSummary,
      title: 'Revenue Summary',
      description:
          'Room revenue, food revenue, misc revenue, and net collections.',
      icon: CupertinoIcons.chart_bar_alt_fill,
      category: ReportCategory.financial,
      route: '/reports/revenue',
      allowedRoles: [
        RoleType.admin,
        RoleType.manager,
        RoleType.owner,
        RoleType.superAdmin,
        RoleType.accountant,
      ],
    ),
    ReportDefinition(
      type: ReportType.expenseReport,
      title: 'Expense Report',
      description:
          'Log of miscellaneous property expenses and operational costs.',
      icon: CupertinoIcons.creditcard,
      category: ReportCategory.financial,
      route: '/reports/misc-expenses',
      allowedRoles: [
        RoleType.admin,
        RoleType.manager,
        RoleType.owner,
        RoleType.superAdmin,
        RoleType.accountant,
      ],
    ),
    ReportDefinition(
      type: ReportType.paymentLogs,
      title: 'Payment Logs',
      description: 'Detailed transaction logs, modes, and receipt statuses.',
      icon: CupertinoIcons.doc_text,
      category: ReportCategory.financial,
      route: '/reports/payment-logs',
      allowedRoles: [
        RoleType.admin,
        RoleType.manager,
        RoleType.owner,
        RoleType.superAdmin,
        RoleType.accountant,
        RoleType.receptionist,
      ],
    ),
    ReportDefinition(
      type: ReportType.outstandingAdvance,
      title: 'Outstanding Advance',
      description: 'Booking totals, paid amounts, and remaining dues.',
      icon: CupertinoIcons.clock,
      category: ReportCategory.financial,
      route: '/reports/outstanding-advance',
      allowedRoles: [
        RoleType.admin,
        RoleType.manager,
        RoleType.owner,
        RoleType.superAdmin,
        RoleType.accountant,
      ],
    ),

    // Operational Reports
    ReportDefinition(
      type: ReportType.activeBookings,
      title: 'Occupancy & Active Bookings',
      description:
          'Current room allocations, stay durations, and occupant details.',
      icon: CupertinoIcons.bed_double,
      category: ReportCategory.operational,
      route: '/reports/active-bookings',
      allowedRoles: [
        RoleType.admin,
        RoleType.manager,
        RoleType.owner,
        RoleType.superAdmin,
        RoleType.receptionist,
      ],
    ),
    ReportDefinition(
      type: ReportType.checkinCheckout,
      title: 'Daily Check-in / Check-out',
      description:
          'Arrivals, departures, and movement logs for selected target dates.',
      icon: CupertinoIcons.arrow_right_arrow_left,
      category: ReportCategory.operational,
      route: '/reports/checkin-checkout',
      allowedRoles: [
        RoleType.admin,
        RoleType.manager,
        RoleType.owner,
        RoleType.superAdmin,
        RoleType.receptionist,
      ],
    ),

    // Guest Reports
    ReportDefinition(
      type: ReportType.occupantsReport,
      title: 'Resident Directory',
      description:
          'Registered occupants, contact numbers, email, and verification IDs.',
      icon: CupertinoIcons.person_2,
      category: ReportCategory.guest,
      route: '/reports/occupants',
      allowedRoles: [
        RoleType.admin,
        RoleType.manager,
        RoleType.owner,
        RoleType.superAdmin,
        RoleType.receptionist,
      ],
    ),
    ReportDefinition(
      type: ReportType.securityDepositReport,
      title: 'Security Deposit Report',
      description:
          'Collected deposits, pending refunds, and occupant verification status.',
      icon: CupertinoIcons.shield,
      category: ReportCategory.guest,
      route: '/reports/security-deposit',
      allowedRoles: [
        RoleType.admin,
        RoleType.manager,
        RoleType.owner,
        RoleType.superAdmin,
        RoleType.accountant,
        RoleType.receptionist,
      ],
    ),
  ];

  static List<ReportDefinition> getByCategory(ReportCategory category) {
    return definitions.where((d) => d.category == category).toList();
  }

  static List<ReportDefinition> getVisibleByCategory(
    ReportCategory category,
    RoleType role, {
    UserPermissionsSummary? livePermissions,
  }) {
    if (livePermissions == null) return const [];
    return definitions
        .where(
          (d) =>
              d.category == category &&
              d.isAuthorizedFor(role, livePermissions: livePermissions),
        )
        .toList();
  }

  /// Evaluates report route access.
  ///
  /// When [requireLivePermissions] is `true` (default), live RBAC is strictly
  /// authoritative and a `null` [livePermissions] fails CLOSED.
  /// Static defaults (`requireLivePermissions: false` with `livePermissions == null`)
  /// may only describe role defaults and NEVER override a revoked permission.
  static bool canAccessRoute(
    String route,
    RoleType role, {
    UserPermissionsSummary? livePermissions,
    bool requireLivePermissions = true,
  }) {
    final normalized = route.split('?').first.trim();
    if (normalized == '/finance' || normalized == '/reports') {
      if (livePermissions == null) {
        return false;
      }
      return livePermissions.isOwner ||
          livePermissions.hasMenuPermission('assets.payments') ||
          livePermissions.hasMenuPermission('reports');
    }
    for (final def in definitions) {
      if (def.route == normalized) {
        if (requireLivePermissions || livePermissions != null) {
          return def.isAuthorizedFor(role, livePermissions: livePermissions);
        }
        return def.isVisibleFor(role);
      }
    }
    // Default-deny unknown report/finance routes.
    return false;
  }

  static ReportDefinition getByType(ReportType type) {
    return definitions.firstWhere((d) => d.type == type);
  }
}
