import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:admin_app/features/dashboard/application/dashboard_notifier.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/navigation/floating_bottom_nav.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Multi-Property Archetype Resolution', () {
    test('maps Hostel, PG, and Co-Living to bed-level monthly hostel mode', () {
      for (final raw in ['Hostel', 'PG / Co-Living', 'Dormitory', 'Paying Guest']) {
        final type = PropertyType.fromString(raw);
        expect(type, PropertyType.hostel, reason: 'Failed for $raw');
        expect(type.usesBedLevelOccupancy, isTrue);
        expect(type.usesMonthlyRentFlow, isTrue);
        expect(type.inventoryMode, InventoryMode.bed);
        expect(type.billingCycle, BillingCycle.monthly);
      }
    });

    test('maps Hotel and Lodge to whole-room nightly mode', () {
      for (final raw in ['Hotel', 'Boutique Hotel', 'Lodge']) {
        final type = PropertyType.fromString(raw);
        expect(type, PropertyType.hotel, reason: 'Failed for $raw');
        expect(type.usesBedLevelOccupancy, isFalse);
        expect(type.usesMonthlyRentFlow, isFalse);
        expect(type.inventoryMode, InventoryMode.room);
        expect(type.billingCycle, BillingCycle.nightly);
      }
    });

    test('maps Tourist Stay, Tent, Resort, Homestay, Cabin to whole-unit stay mode', () {
      for (final raw in [
        'Tourist Stay / Tent',
        'Luxury Tent Camp',
        'Hilltop Resort',
        'Homestay',
        'Villa',
        'Glamping Cabin',
      ]) {
        final type = PropertyType.fromString(raw);
        expect(type, PropertyType.stay, reason: 'Failed for $raw');
        expect(type.usesBedLevelOccupancy, isFalse);
        expect(type.usesMonthlyRentFlow, isFalse);
        expect(type.inventoryMode, InventoryMode.unit);
        expect(type.billingCycle, BillingCycle.nightly);
      }
    });
  });

  group('Adaptive Bottom Navigation & Live RBAC Filtering', () {
    test('adapts Phase 2 primary tab labels cleanly across Hostel, Hotel, and Stay', () {
      final hostelLabels = buildAdaptivePrimaryTabs(PropertyType.hostel)
          .map((t) => t.label)
          .toList();
      final hotelLabels = buildAdaptivePrimaryTabs(PropertyType.hotel)
          .map((t) => t.label)
          .toList();
      final stayLabels = buildAdaptivePrimaryTabs(PropertyType.stay)
          .map((t) => t.label)
          .toList();

      expect(hostelLabels, ['Home', 'Bookings', 'Finance', 'Ops']);
      expect(hotelLabels, ['Home', 'Stays', 'Finance', 'Ops']);
      expect(stayLabels, ['Home', 'Stays', 'Finance', 'Ops']);
    });

    test('hides Finance tab for staff without payment/report permission and unlocks when granted', () {
      const bookingOnlyStaff = UserPermissionsSummary(
        userId: 9,
        role: 'Staff',
        isOwner: false,
        menuPermissions: [
          MenuPermissionItem(menuKey: 'assets.rooms', canView: true),
          MenuPermissionItem(menuKey: 'booking', canView: true, canCreate: true),
        ],
      );

      final restrictedTabs = buildAdaptivePrimaryTabs(PropertyType.hostel)
          .where((t) => t.isVisibleFor(bookingOnlyStaff))
          .map((t) => t.label)
          .toList();
      expect(restrictedTabs, ['Home', 'Bookings', 'Ops']);

      const financeDelegatedStaff = UserPermissionsSummary(
        userId: 9,
        role: 'Staff',
        isOwner: false,
        menuPermissions: [
          MenuPermissionItem(menuKey: 'assets.rooms', canView: true),
          MenuPermissionItem(menuKey: 'booking', canView: true, canCreate: true),
          MenuPermissionItem(menuKey: 'assets.payments', canView: true, canCreate: true),
        ],
      );

      final delegatedTabs = buildAdaptivePrimaryTabs(PropertyType.hostel)
          .where((t) => t.isVisibleFor(financeDelegatedStaff))
          .map((t) => t.label)
          .toList();
      expect(delegatedTabs, ['Home', 'Bookings', 'Finance', 'Ops']);
    });
  });

  group('DashboardNotifier Live Multi-Property & Permission Adaptation', () {
    test('switches quick actions dynamically across Hostel, Hotel, and Stay', () {
      final notifier = DashboardNotifier();
      const ownerUser = UserModel(
        userId: 1,
        fullName: 'Owner',
        email: 'owner@dormin.app',
        role: 'Admin',
        propertyType: 'Hostel',
        propertyId: 1,
        isAdmin: true,
        isStaff: false,
        isSuperSuperAdmin: false,
        isSuperAdmin: false,
        subscriptionStatus: true,
        subscriptionExpiry: false,
      );

      notifier.syncWithUser(
        ownerUser,
        activePropertyName: 'Sunrise Hostel',
        activePropertyType: PropertyType.hostel,
      );
      expect(
        notifier.state.quickActions.map((q) => q.title).toList(),
        ['Admit Resident', 'Collect Rent', 'Bed Map', 'Add Expense'],
      );

      notifier.syncWithUser(
        ownerUser,
        activePropertyName: 'Grand Plaza Hotel',
        activePropertyType: PropertyType.hotel,
      );
      expect(
        notifier.state.quickActions.map((q) => q.title).toList(),
        ['New Booking', 'Collect Payment', 'Room Board', 'Add Expense'],
      );

      notifier.syncWithUser(
        ownerUser,
        activePropertyName: 'Munnar Tent Stays',
        activePropertyType: PropertyType.stay,
      );
      expect(
        notifier.state.quickActions.map((q) => q.title).toList(),
        ['New Stay', 'Collect Payment', 'Stay Units', 'Add Expense'],
      );
    });

    test('filters quick actions using delegated staff permissions', () {
      final notifier = DashboardNotifier();
      const staffUser = UserModel(
        userId: 12,
        fullName: 'Desk Staff',
        email: 'desk@dormin.app',
        role: 'Staff',
        propertyType: 'Hotel',
        propertyId: 2,
        isAdmin: false,
        isStaff: true,
        isSuperSuperAdmin: false,
        isSuperAdmin: false,
        subscriptionStatus: true,
        subscriptionExpiry: false,
      );
      const perms = UserPermissionsSummary(
        userId: 12,
        role: 'Staff',
        isOwner: false,
        menuPermissions: [
          MenuPermissionItem(menuKey: 'booking', canView: true, canCreate: true),
          MenuPermissionItem(menuKey: 'assets.rooms', canView: true),
        ],
      );

      notifier.syncWithUser(
        staffUser,
        activePropertyName: 'Grand Plaza Hotel',
        activePropertyType: PropertyType.hotel,
        permissions: perms,
      );

      expect(
        notifier.state.quickActions.map((q) => q.title).toList(),
        ['New Booking', 'Room Board'],
      );
    });
  });
}
