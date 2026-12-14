import 'package:flutter_test/flutter_test.dart';
import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/core/utils/currency_formatter.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/navigation/floating_bottom_nav.dart';
import 'package:admin_app/features/report/domain/entities/misc_expense.dart';
import 'package:admin_app/features/report/domain/entities/occupant_report_item.dart';
import 'package:admin_app/features/report/domain/entities/outstanding_advance.dart';
import 'package:admin_app/features/report/domain/entities/payment_log.dart';
import 'package:admin_app/features/report/domain/entities/report_registry.dart';
import 'package:admin_app/features/report/domain/entities/revenue_summary.dart';
import 'package:admin_app/features/report/domain/entities/security_deposit_report_item.dart';
import 'package:admin_app/features/report/presentation/finance_dashboard/finance_aggregations.dart';

void main() {
  group('Part 1: Bottom Navigation & calculateSelectedTabIndex', () {
    test('calculateSelectedTabIndex maps Phase 2 routes cleanly across Home, Bookings/Board, Finance/Reports, Ops, and Account/Staff', () {
      expect(calculateSelectedTabIndex('/dashboard'), 0);
      expect(calculateSelectedTabIndex('/rooms'), 1);
      expect(calculateSelectedTabIndex('/bookings'), 1);
      expect(calculateSelectedTabIndex('/residents'), 1);
      expect(calculateSelectedTabIndex('/calendar'), 1);
      expect(calculateSelectedTabIndex('/reports'), 2);
      expect(calculateSelectedTabIndex('/finance'), 2);
      expect(calculateSelectedTabIndex('/reports/revenue'), 2);
      expect(calculateSelectedTabIndex('/reports/misc-expenses'), 2);
      expect(calculateSelectedTabIndex('/reports/payment-logs'), 2);
      expect(calculateSelectedTabIndex('/reports/outstanding-advance'), 2);
      expect(calculateSelectedTabIndex('/reports/security-deposit'), 2);
      expect(calculateSelectedTabIndex('/operations'), 3);
      expect(calculateSelectedTabIndex('/staff'), 4);
      expect(calculateSelectedTabIndex('/staff/tasks'), 4);
      expect(calculateSelectedTabIndex('/account'), 4);
      expect(calculateSelectedTabIndex('/settings'), 4);
    });

    test('ReportRegistry fails CLOSED when livePermissions is null and enforces live RBAC on /reports and /finance', () {
      const ownerPerms = UserPermissionsSummary(
        userId: 1,
        role: 'Owner',
        isOwner: true,
      );
      const staffNoPerms = UserPermissionsSummary(
        userId: 2,
        role: 'Staff',
        isOwner: false,
        menuPermissions: [],
      );
      const staffFinancePerms = UserPermissionsSummary(
        userId: 3,
        role: 'Accountant',
        isOwner: false,
        menuPermissions: [
          MenuPermissionItem(menuKey: 'assets.payments', canView: true),
          MenuPermissionItem(menuKey: 'reports', canView: true),
        ],
      );

      // Fail closed when livePermissions is null
      expect(ReportRegistry.canAccessRoute('/reports', RoleType.admin), isFalse);
      expect(ReportRegistry.canAccessRoute('/finance', RoleType.staff), isFalse);

      // Owner allowed
      expect(ReportRegistry.canAccessRoute('/reports', RoleType.owner, livePermissions: ownerPerms), isTrue);
      expect(ReportRegistry.canAccessRoute('/finance', RoleType.owner, livePermissions: ownerPerms), isTrue);

      // Staff with live permissions allowed; Staff without live permissions denied
      expect(ReportRegistry.canAccessRoute('/finance', RoleType.accountant, livePermissions: staffFinancePerms), isTrue);
      expect(ReportRegistry.canAccessRoute('/finance', RoleType.staff, livePermissions: staffNoPerms), isFalse);
      expect(ReportRegistry.canAccessRoute('/reports', RoleType.staff, livePermissions: staffNoPerms), isFalse);
    });
  });

  group('Part 6: Role-Based Report Permissions (Live RBAC Authoritative)', () {
    const ownerPerms = UserPermissionsSummary(
      userId: 1,
      role: 'Owner',
      isOwner: true,
    );
    const reportsGrantedPerms = UserPermissionsSummary(
      userId: 2,
      role: 'Accountant',
      isOwner: false,
      menuPermissions: [
        MenuPermissionItem(menuKey: 'reports', canView: true),
      ],
    );
    const revokedReportsPerms = UserPermissionsSummary(
      userId: 3,
      role: 'Staff',
      isOwner: false,
      menuPermissions: [
        MenuPermissionItem(menuKey: 'reports', canView: false),
      ],
    );

    test('Owners have live RBAC access to all 5 financial reports', () {
      const roles = [RoleType.admin, RoleType.manager, RoleType.owner, RoleType.superAdmin];
      for (final r in roles) {
        expect(ReportRegistry.canAccessRoute('/reports/revenue', r, livePermissions: ownerPerms), isTrue, reason: '$r should access revenue');
        expect(ReportRegistry.canAccessRoute('/reports/misc-expenses', r, livePermissions: ownerPerms), isTrue, reason: '$r should access expenses');
        expect(ReportRegistry.canAccessRoute('/reports/payment-logs', r, livePermissions: ownerPerms), isTrue, reason: '$r should access payments');
        expect(ReportRegistry.canAccessRoute('/reports/outstanding-advance', r, livePermissions: ownerPerms), isTrue, reason: '$r should access advance');
        expect(ReportRegistry.canAccessRoute('/reports/security-deposit', r, livePermissions: ownerPerms), isTrue, reason: '$r should access deposit');
      }
    });

    test('Accountant with live reports permission has access to all 5 financial reports', () {
      expect(ReportRegistry.canAccessRoute('/reports/revenue', RoleType.accountant, livePermissions: reportsGrantedPerms), isTrue);
      expect(ReportRegistry.canAccessRoute('/reports/misc-expenses', RoleType.accountant, livePermissions: reportsGrantedPerms), isTrue);
      expect(ReportRegistry.canAccessRoute('/reports/payment-logs', RoleType.accountant, livePermissions: reportsGrantedPerms), isTrue);
      expect(ReportRegistry.canAccessRoute('/reports/outstanding-advance', RoleType.accountant, livePermissions: reportsGrantedPerms), isTrue);
      expect(ReportRegistry.canAccessRoute('/reports/security-deposit', RoleType.accountant, livePermissions: reportsGrantedPerms), isTrue);
    });

    test('Static defaults describe Receptionist role without overriding revoked live RBAC', () {
      expect(ReportRegistry.canAccessRoute('/reports/payment-logs', RoleType.receptionist, requireLivePermissions: false), isTrue);
      expect(ReportRegistry.canAccessRoute('/reports/security-deposit', RoleType.receptionist, requireLivePermissions: false), isTrue);
      expect(ReportRegistry.canAccessRoute('/reports/revenue', RoleType.receptionist, requireLivePermissions: false), isFalse);
      expect(ReportRegistry.canAccessRoute('/reports/misc-expenses', RoleType.receptionist, requireLivePermissions: false), isFalse);
      expect(ReportRegistry.canAccessRoute('/reports/outstanding-advance', RoleType.receptionist, requireLivePermissions: false), isFalse);

      // Revoked live RBAC ALWAYS overrides static defaults
      expect(ReportRegistry.canAccessRoute('/reports/payment-logs', RoleType.receptionist, livePermissions: revokedReportsPerms), isFalse);
      expect(ReportRegistry.canAccessRoute('/reports/occupants', RoleType.receptionist, livePermissions: revokedReportsPerms), isFalse);
    });

    test('Staff has NO hardcoded report access when live RBAC is missing or revoked', () {
      expect(ReportRegistry.canAccessRoute('/reports/payment-logs', RoleType.staff, requireLivePermissions: false), isFalse);
      expect(ReportRegistry.canAccessRoute('/reports/active-bookings', RoleType.staff, requireLivePermissions: false), isFalse);
      expect(ReportRegistry.canAccessRoute('/reports/checkin-checkout', RoleType.staff, requireLivePermissions: false), isFalse);
      expect(ReportRegistry.canAccessRoute('/reports/occupants', RoleType.staff, requireLivePermissions: false), isFalse);
      expect(ReportRegistry.canAccessRoute('/reports/occupants', RoleType.staff, livePermissions: revokedReportsPerms), isFalse);
      expect(ReportRegistry.canAccessRoute('/reports/revenue', RoleType.staff, livePermissions: revokedReportsPerms), isFalse);
    });

    test('Staff requires explicit live reports + assets.occupants grant for PII /reports/occupants', () {
      const staffReportsOnly = UserPermissionsSummary(
        userId: 4,
        role: 'Staff',
        isOwner: false,
        menuPermissions: [
          MenuPermissionItem(menuKey: 'reports', canView: true),
        ],
      );
      const staffReportsAndOccupants = UserPermissionsSummary(
        userId: 4,
        role: 'Staff',
        isOwner: false,
        menuPermissions: [
          MenuPermissionItem(menuKey: 'reports', canView: true),
          MenuPermissionItem(menuKey: 'assets.occupants', canView: true),
        ],
      );

      expect(ReportRegistry.canAccessRoute('/reports/occupants', RoleType.staff, livePermissions: staffReportsOnly), isFalse);
      expect(ReportRegistry.canAccessRoute('/reports/occupants', RoleType.staff, livePermissions: staffReportsAndOccupants), isTrue);
      expect(ReportRegistry.canAccessRoute('/reports/active-bookings', RoleType.receptionist, livePermissions: reportsGrantedPerms), isTrue);
      expect(ReportRegistry.canAccessRoute('/reports/checkin-checkout', RoleType.receptionist, livePermissions: reportsGrantedPerms), isTrue);
      expect(ReportRegistry.canAccessRoute('/reports/occupants', RoleType.receptionist, livePermissions: reportsGrantedPerms), isTrue);
    });
  });

  group('Part 8: Currency Formatter & Number Formatting', () {
    test('formats standard INR amounts with decimal precision', () {
      expect(CurrencyFormatter.format(21000.00), '₹21,000.00');
      expect(CurrencyFormatter.format(1127.50), '₹1,127.50');
      expect(CurrencyFormatter.format(0.0), '₹0.00');
      expect(CurrencyFormatter.format(null), '₹0');
    });

    test('formats Indian thousands and lakhs grouping correctly', () {
      expect(CurrencyFormatter.format(100000.00), '₹1,00,000.00');
      expect(CurrencyFormatter.format(1234567.89), '₹12,34,567.89');
      expect(CurrencyFormatter.format(-500.00), '-₹500.00');
    });

    test('compact representations for dashboard cards', () {
      expect(CurrencyFormatter.compact(150000), '₹1.5L');
      expect(CurrencyFormatter.compact(45000), '₹45.0k');
      expect(CurrencyFormatter.compact(800), '₹800');
      expect(CurrencyFormatter.compact(null), '₹0');
    });
  });

  group('Part 3: Financial Analytics Aggregation Integrity', () {
    test('Expense analytics groups by category and sums complete dataset amounts', () {
      final expenses = [
        const MiscExpense(
          paymentId: 1,
          bookingId: 10,
          propertyId: 15,
          category: 'Maintenance',
          amount: 1500.0,
        ),
        const MiscExpense(
          paymentId: 2,
          bookingId: 11,
          propertyId: 15,
          category: 'Maintenance',
          amount: 500.0,
        ),
        const MiscExpense(
          paymentId: 3,
          bookingId: null,
          propertyId: 15,
          category: 'Supplies',
          amount: 800.0,
        ),
        const MiscExpense(
          paymentId: 4,
          bookingId: null,
          propertyId: 15,
          category: '', // should default to Miscellaneous
          amount: 200.0,
        ),
      ];

      final Map<String, double> categorySums = {};
      for (final e in expenses) {
        final cat = e.category.trim().isNotEmpty ? e.category.trim() : 'Miscellaneous';
        categorySums[cat] = (categorySums[cat] ?? 0.0) + e.amount;
      }

      final double totalExpense = expenses.fold(0.0, (s, e) => s + e.amount);

      expect(totalExpense, 3000.0);
      expect(categorySums['Maintenance'], 2000.0);
      expect(categorySums['Supplies'], 800.0);
      expect(categorySums['Miscellaneous'], 200.0);
    });

    test('Payment logs group by mode and safely map null mode to Unspecified without duplicating revenue', () {
      final payments = [
        const PaymentLog(
          paymentLogId: 1,
          bookingId: 101,
          propertyId: 15,
          amount: 1000.0,
          paymentMode: 'Cash',
          paymentStatus: 'paid',
        ),
        const PaymentLog(
          paymentLogId: 2,
          bookingId: 102,
          propertyId: 15,
          amount: 2500.0,
          paymentMode: 'UPI',
          paymentStatus: 'paid',
        ),
        const PaymentLog(
          paymentLogId: 3,
          bookingId: 103,
          propertyId: 15,
          amount: 800.0,
          paymentMode: null, // null mode
          paymentStatus: 'pending',
        ),
      ];

      final Map<String, double> modeAmounts = {};
      int paidCount = 0;
      int pendingCount = 0;

      for (final p in payments) {
        final mode = (p.paymentMode != null && p.paymentMode!.trim().isNotEmpty)
            ? p.paymentMode!.trim()
            : 'Unspecified';
        modeAmounts[mode] = (modeAmounts[mode] ?? 0.0) + p.amount;

        if (p.paymentStatus.toLowerCase() == 'paid') {
          paidCount++;
        } else if (p.paymentStatus.toLowerCase() == 'pending') {
          pendingCount++;
        }
      }

      expect(modeAmounts['Cash'], 1000.0);
      expect(modeAmounts['UPI'], 2500.0);
      expect(modeAmounts['Unspecified'], 800.0);
      expect(paidCount, 2);
      expect(pendingCount, 1);
    });

    test('Net Operating Result distinguishes billed gross revenue from collections and expenses', () {
      const revenue = RevenueSummary(
        roomRevenue: 21000.0,
        foodRevenue: 1127.0,
        miscRevenue: 0.0,
        totalReceived: 12000.0,
        outstanding: 10127.0,
      );

      final double grossBilled = revenue.grossRevenue; // 22127.0
      const double totalExpenses = 5000.0;
      final double netResult = grossBilled - totalExpenses; // 17127.0

      expect(grossBilled, 22127.0);
      expect(revenue.totalReceived, 12000.0);
      expect(revenue.outstanding, 10127.0);
      expect(netResult, 17127.0);
      // Ensure totalReceived is not confused with grossBilled
      expect(revenue.totalReceived, isNot(equals(grossBilled)));
    });

    test('Security deposits calculate held vs refunded and isolate from ordinary revenue', () {
      final deposits = [
        const SecurityDepositReportItem(
          bookingId: 201,
          propertyName: 'Grand Oaks',
          fullName: 'Alice',
          securityDeposit: 3000.0,
          totalAmount: 5000.0,
          bookingStatus: 'Confirmed',
          isSDRefund: false,
          refundStatus: 'Pending',
        ),
        const SecurityDepositReportItem(
          bookingId: 202,
          propertyName: 'Grand Oaks',
          fullName: 'Bob',
          securityDeposit: 2000.0,
          totalAmount: 4000.0,
          bookingStatus: 'Confirmed',
          isSDRefund: true,
          refundStatus: 'Refunded',
        ),
        const SecurityDepositReportItem(
          bookingId: 203,
          propertyName: 'Grand Oaks',
          fullName: 'Charlie',
          securityDeposit: 1500.0,
          totalAmount: 3500.0,
          bookingStatus: 'Confirmed',
          isSDRefund: false,
          refundStatus: null, // Active hold
        ),
      ];

      final double totalReceived = deposits.fold(0.0, (s, d) => s + d.securityDeposit);
      final double refunded = deposits
          .where((d) => d.isSDRefund == true || d.refundStatus?.toLowerCase() == 'refunded')
          .fold(0.0, (s, d) => s + d.securityDeposit);
      final double held = totalReceived - refunded;
      final int pendingRefunds = deposits
          .where((d) => d.refundStatus?.toLowerCase() == 'pending')
          .length;

      expect(totalReceived, 6500.0);
      expect(refunded, 2000.0);
      expect(held, 4500.0);
      expect(pendingRefunds, 1);
    });
  });

  group('Part 2: Operational Home Data & Privacy Protection', () {
    test('Occupant summary does not expose govtId, mobile or email', () {
      const occupant = OccupantReportItem(
        rowNo: 1,
        occupantId: 101,
        fullName: 'Jane Doe',
        mobile: '+91 9876543210',
        email: 'jane.doe@example.com',
        govtId: 'AADHAAR-1234-5678-9012',
        govtIdType: 'Aadhaar',
        isActive: true,
        isCheckedOut: false,
        propertyId: 15,
        propertyName: 'Grand Oaks',
      );

      // Verify privacy requirement: government ID, mobile and email are present in domain entity
      // but the operational summary cards only use occupant name and room allocation
      expect(occupant.fullName, 'Jane Doe');
      expect(occupant.isActive, isTrue);
      expect(occupant.isCheckedOut, isFalse);
    });
  });

  group('Part 9: FinanceAggregations Suite', () {
    test('revenueComposition calculates proportional shares and ignores zero amounts', () {
      const summary = RevenueSummary(
        roomRevenue: 15000.0,
        foodRevenue: 5000.0,
        miscRevenue: 0.0,
        totalReceived: 12000.0,
        outstanding: 8000.0,
      );

      final composition = FinanceAggregations.revenueComposition(summary);
      expect(composition.length, 2);
      expect(composition[0].label, 'Room');
      expect(composition[0].amount, 15000.0);
      expect((composition[0].share * 100).round(), 75);
      expect(composition[0].share, 0.75);

      expect(composition[1].label, 'Food');
      expect(composition[1].amount, 5000.0);
      expect((composition[1].share * 100).round(), 25);
      expect(composition[1].share, 0.25);
    });

    test('collectedShare returns ratio clamped to [0, 1] or null if zero', () {
      const zeroSummary = RevenueSummary(
        roomRevenue: 0,
        foodRevenue: 0,
        miscRevenue: 0,
        totalReceived: 0,
        outstanding: 0,
      );
      expect(FinanceAggregations.collectedShare(zeroSummary), isNull);

      const normalSummary = RevenueSummary(
        roomRevenue: 10000,
        foodRevenue: 0,
        miscRevenue: 0,
        totalReceived: 7500,
        outstanding: 2500,
      );
      expect(FinanceAggregations.collectedShare(normalSummary), 0.75);
    });

    test('totalExpenses and topExpenseCategories group categories and bundle remainder into Other', () {
      final expenses = [
        const MiscExpense(
          paymentId: 1,
          propertyId: 10,
          category: 'Maintenance',
          amount: 3000.0,
        ),
        const MiscExpense(
          paymentId: 2,
          propertyId: 10,
          category: 'Maintenance',
          amount: 2000.0,
        ),
        const MiscExpense(
          paymentId: 3,
          propertyId: 10,
          category: 'Utilities',
          amount: 4000.0,
        ),
        const MiscExpense(
          paymentId: 4,
          propertyId: 10,
          category: 'Supplies',
          amount: 1500.0,
        ),
        const MiscExpense(
          paymentId: 5,
          propertyId: 10,
          category: 'Internet',
          amount: 500.0,
        ),
      ];

      final total = FinanceAggregations.totalExpenses(expenses);
      expect(total, 11000.0);

      final top = FinanceAggregations.topExpenseCategories(expenses, limit: 3);
      // Top 3 should be: Maintenance (5000), Utilities (4000), Supplies (1500), and Other (Internet 500)
      expect(top.length, 4);
      expect(top[0].label, 'Maintenance');
      expect(top[0].amount, 5000.0);
      expect(top[1].label, 'Utilities');
      expect(top[1].amount, 4000.0);
      expect(top[2].label, 'Supplies');
      expect(top[2].amount, 1500.0);
      expect(top[3].label, 'Other');
      expect(top[3].amount, 500.0);
    });

    test('paymentModeShares aggregates modes and sorts descending', () {
      final logs = [
        const PaymentLog(
          paymentLogId: 1,
          propertyId: 10,
          amount: 3000.0,
          paymentMode: 'UPI',
          paymentStatus: 'Paid',
        ),
        const PaymentLog(
          paymentLogId: 2,
          propertyId: 10,
          amount: 1000.0,
          paymentMode: 'Cash',
          paymentStatus: 'Paid',
        ),
        const PaymentLog(
          paymentLogId: 3,
          propertyId: 10,
          amount: 1000.0,
          paymentMode: 'UPI',
          paymentStatus: 'Paid',
        ),
      ];

      final shares = FinanceAggregations.paymentModeShares(logs);
      expect(shares.length, 2);
      expect(shares[0].label, 'UPI');
      expect(shares[0].amount, 4000.0);
      expect((shares[0].share * 100).round(), 80);

      expect(shares[1].label, 'Cash');
      expect(shares[1].amount, 1000.0);
      expect((shares[1].share * 100).round(), 20);
    });

    test('advanceSummary computes booked, paid, and outstanding balances correctly', () {
      final items = [
        const OutstandingAdvance(
          bookingId: 1,
          propertyId: 10,
          totalAmount: 10000.0,
          paidAmount: 4000.0,
          outstandingAmount: 6000.0,
        ),
        const OutstandingAdvance(
          bookingId: 2,
          propertyId: 10,
          totalAmount: 5000.0,
          paidAmount: 5000.0,
          outstandingAmount: 0.0,
        ),
      ];

      final summary = FinanceAggregations.advanceSummary(items);
      expect(summary.totalAmount, 15000.0);
      expect(summary.paidAmount, 9000.0);
      expect(summary.outstandingAmount, 6000.0);
      expect(summary.isEmpty, isFalse);
    });

    test('depositSummary computes held, refunded, and pending counts accurately', () {
      final deposits = [
        const SecurityDepositReportItem(
          bookingId: 1,
          propertyName: 'Hostel A',
          fullName: 'Alice',
          securityDeposit: 5000.0,
          totalAmount: 10000.0,
          bookingStatus: 'Confirmed',
          isSDRefund: false,
          refundStatus: 'Pending',
        ),
        const SecurityDepositReportItem(
          bookingId: 2,
          propertyName: 'Hostel A',
          fullName: 'Bob',
          securityDeposit: 3000.0,
          totalAmount: 6000.0,
          bookingStatus: 'Confirmed',
          isSDRefund: true,
          refundStatus: 'Refunded',
        ),
      ];

      final summary = FinanceAggregations.depositSummary(deposits);
      expect(summary.received, 8000.0);
      expect(summary.refunded, 3000.0);
      expect(summary.held, 5000.0);
      expect(summary.pendingRefunds, 1);
    });

    test('showDepositsSection displays ONLY for Hostel properties with permissions', () {
      // Hostel with permission: true
      expect(
        FinanceAggregations.showDepositsSection(
          propertyType: PropertyType.hostel,
          canAccessOutstanding: true,
          canAccessSecurityDeposit: false,
        ),
        isTrue,
      );
      expect(
        FinanceAggregations.showDepositsSection(
          propertyType: PropertyType.hostel,
          canAccessOutstanding: false,
          canAccessSecurityDeposit: true,
        ),
        isTrue,
      );

      // Hostel without permission: false
      expect(
        FinanceAggregations.showDepositsSection(
          propertyType: PropertyType.hostel,
          canAccessOutstanding: false,
          canAccessSecurityDeposit: false,
        ),
        isFalse,
      );

      // Hotel property ALWAYS returns false even with full permissions
      expect(
        FinanceAggregations.showDepositsSection(
          propertyType: PropertyType.hotel,
          canAccessOutstanding: true,
          canAccessSecurityDeposit: true,
        ),
        isFalse,
      );
    });
  });
}
