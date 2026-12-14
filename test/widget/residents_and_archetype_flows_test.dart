import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/features/residents/infrastructure/dtos/resident_dtos.dart';
import 'package:admin_app/features/residents/presentation/widgets/resident_card.dart';
import 'package:admin_app/features/rooms/infrastructure/dtos/room_bed_dtos.dart';
import 'package:admin_app/features/rooms/presentation/widgets/room_floor_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ownerPerms = UserPermissionsSummary(
    userId: 1,
    role: 'Admin',
    isOwner: true,
    menuPermissions: [],
  );

  const sampleRoom = RoomItemDto(
    roomId: 101,
    propertyId: 1,
    roomNumber: '101',
    roomTypeName: 'Deluxe AC',
    floorName: 'Floor 1',
    monthlyRent: 3200,
    capacity: 2,
    isAc: true,
    beds: [
      BedItemDto(
        bedId: 1,
        roomId: 101,
        bedNumber: 'B1',
        status: BedStatus.vacant,
        monthlyRent: 3200,
      ),
      BedItemDto(
        bedId: 2,
        roomId: 101,
        bedNumber: 'B2',
        status: BedStatus.vacant,
        monthlyRent: 3200,
      ),
    ],
  );

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [
        permissionsProvider.overrideWith((ref) async => ownerPerms),
      ],
      child: MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child))),
    );
  }

  group('Archetype-Adaptive RoomFloorCard', () {
    testWidgets('renders Hostel bed-level tiles with B1/B2 and /mo tariff', (tester) async {
      await tester.pumpWidget(
        wrap(
          RoomFloorCard(
            room: sampleRoom,
            propertyType: PropertyType.hostel,
            onRoomTap: () {},
            onBedTap: (_) {},
            onAddBedTap: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Room 101'), findsOneWidget);
      expect(find.text('B1'), findsOneWidget);
      expect(find.text('B2'), findsOneWidget);
      expect(find.text('Book Room'), findsNothing);
    });

    testWidgets('renders Hotel whole-room card hiding bed slots and showing Book Room CTA', (tester) async {
      var booked = false;
      await tester.pumpWidget(
        wrap(
          RoomFloorCard(
            room: sampleRoom,
            propertyType: PropertyType.hotel,
            onRoomTap: () {},
            onBedTap: (_) {},
            onAddBedTap: () {},
            onBookWholeUnitTap: () => booked = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Room 101'), findsOneWidget);
      expect(find.text('Available'), findsOneWidget);
      expect(find.text('Book Room'), findsOneWidget);
      expect(find.text('B1'), findsNothing);

      await tester.tap(find.byKey(const Key('book_whole_unit_101')));
      expect(booked, isTrue);
    });

    testWidgets('renders Tourist Stay whole-unit card with Unit prefix and Book Stay CTA', (tester) async {
      await tester.pumpWidget(
        wrap(
          RoomFloorCard(
            room: sampleRoom,
            propertyType: PropertyType.stay,
            onRoomTap: () {},
            onBedTap: (_) {},
            onAddBedTap: () {},
            onBookWholeUnitTap: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unit 101'), findsOneWidget);
      expect(find.text('Book Stay'), findsOneWidget);
      expect(find.text('B1'), findsNothing);
    });
  });

  group('ResidentCard Apple HIG Actions & Masked KYC', () {
    testWidgets('shows masked Aadhaar, Rent Due badge, and triggers roster actions (Dues, Remind, Leave, Booking)', (tester) async {
      var duesTapped = false;
      var remindTapped = false;
      var leaveTapped = false;
      var bookingTapped = false;

      const resident = ResidentItemDto(
        occupantId: 42,
        bookingId: 901,
        fullName: 'Vikram Menon',
        mobile: '9876543210',
        roomNumber: '202',
        bedNumber: 'A',
        monthlyRent: 8500,
        pendingFee: 8500,
        feeStatus: 'Due',
        maskedGovtId: 'XXXX-XXXX-4321',
      );

      await tester.pumpWidget(
        wrap(
          ResidentCard(
            resident: resident,
            onOpenDues: () => duesTapped = true,
            onRemind: () => remindTapped = true,
            onLeaveAction: () => leaveTapped = true,
            onOpenBooking: () => bookingTapped = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Vikram Menon'), findsOneWidget);
      expect(find.text('Room 202 · Bed A'), findsOneWidget);
      expect(find.text('Rent Due'), findsOneWidget);
      expect(find.text('XXXX-XXXX-4321'), findsOneWidget);

      await tester.tap(find.byKey(const Key('resident_dues_42')));
      await tester.tap(find.byKey(const Key('resident_remind_42')));
      await tester.tap(find.byKey(const Key('resident_leave_42')));
      await tester.tap(find.byKey(const Key('resident_booking_42')));

      expect(duesTapped, isTrue);
      expect(remindTapped, isTrue);
      expect(leaveTapped, isTrue);
      expect(bookingTapped, isTrue);
    });
  });
}
