import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/features/bookings/infrastructure/dtos/booking_dtos.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/navigation/floating_bottom_nav.dart';
import 'package:admin_app/features/residents/application/residents_notifier.dart';
import 'package:admin_app/features/residents/domain/repositories/i_residents_repository.dart';
import 'package:admin_app/features/residents/infrastructure/dtos/resident_dtos.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeResidentsRepository implements IResidentsRepository {
  List<ResidentItemDto> residents = [];
  List<ActiveLeaveDto> activeLeaves = [];
  bool shouldFail = false;

  int markPaidCalls = 0;
  int reminderCalls = 0;
  int leaveCreateCalls = 0;
  int leaveReturnCalls = 0;
  int checkoutCalls = 0;
  int admitCalls = 0;

  @override
  Future<List<ResidentItemDto>> getResidents({
    required int propertyId,
    int page = 1,
    int pageSize = 100,
  }) async {
    if (shouldFail) throw Exception('Simulated server error');
    return residents;
  }

  @override
  Future<List<ActiveLeaveDto>> getActiveLeaves({
    required int propertyId,
    int page = 1,
    int pageSize = 100,
  }) async {
    return activeLeaves;
  }

  @override
  Future<String> admitResident(CreateResidentPayload payload) async {
    admitCalls++;
    residents = [
      ...residents,
      ResidentItemDto(
        occupantId: 99,
        propertyId: payload.propertyId,
        roomId: payload.roomId,
        bedId: payload.bedId,
        fullName: payload.fullName,
        mobile: payload.mobile,
        roomNumber: '101',
        bedNumber: 'B1',
        monthlyRent: 8000,
        pendingFee: 0,
      ),
    ];
    return 'Resident admitted';
  }

  @override
  Future<String> checkoutResident(CheckoutResidentPayload payload) async {
    checkoutCalls++;
    residents = residents
        .where((r) => r.occupantId != payload.occupantId)
        .toList();
    return 'Vacated';
  }

  @override
  Future<String> createLeaveRequest(LeaveRequestPayload payload) async {
    leaveCreateCalls++;
    activeLeaves = [
      ...activeLeaves,
      ActiveLeaveDto(
        leaveId: 501,
        occupantId: payload.occupantId,
        fromDate: payload.fromDate.toIso8601String(),
        toDate: payload.toDate.toIso8601String(),
        reason: payload.reason,
      ),
    ];
    return 'Leave recorded';
  }

  @override
  Future<String> deleteResident(int occupantId) async => 'Deleted';

  @override
  Future<String> markFeeAsPaid(MarkFeePaidPayload payload) async {
    markPaidCalls++;
    residents = residents.map((r) {
      if (r.occupantId == payload.occupantId) {
        return r.copyWith(pendingFee: 0, feeStatus: 'Paid');
      }
      return r;
    }).toList();
    return 'Paid';
  }

  @override
  Future<String> markLeaveReturn({
    required int propertyId,
    required int occupantId,
    int? leaveId,
  }) async {
    leaveReturnCalls++;
    activeLeaves = activeLeaves
        .where((l) => l.occupantId != occupantId)
        .toList();
    return 'Returned';
  }

  @override
  Future<String> sendFeeReminder({
    required int propertyId,
    required int occupantId,
    double? dueAmount,
  }) async {
    reminderCalls++;
    return 'Reminder sent';
  }

  @override
  Future<void> sendWhatsAppReminder({
    required String mobile,
    required String message,
  }) async {}

  @override
  Future<String> updateResident(UpdateResidentPayload payload) async =>
      'Updated';
}

void main() {
  group('ResidentItemDto & Leave Merge Logic', () {
    test('masks Aadhaar PII and computes due status accurately', () {
      final dto = ResidentItemDto.fromApiMap(<String, dynamic>{
        'OccupantId': 11,
        'PropertyId': 5,
        'FullName': 'Aarav Menon',
        'Mobile': '9876543210',
        'RoomNumber': '204',
        'BedNumber': 'A',
        'MonthlyRent': 7500,
        'PendingFee': 3500,
        'GovtId': '123456789012',
      });

      expect(dto.occupantId, 11);
      expect(dto.initials, 'AM');
      expect(dto.unitLabel, 'Room 204 · Bed A');
      expect(dto.hasRentDue, isTrue);
      expect(dto.maskedGovtId, 'XXXX-XXXX-9012');
    });

    test('merges active leaves onto matching residents', () {
      const r1 = ResidentItemDto(occupantId: 1, fullName: 'Rohan');
      const r2 = ResidentItemDto(occupantId: 2, fullName: 'Diya');
      const leave = ActiveLeaveDto(
        leaveId: 77,
        occupantId: 2,
        fromDate: '2026-12-08',
        toDate: '2026-12-12',
        reason: 'Festival',
      );

      final merged = mergeResidentsWithActiveLeaves([r1, r2], [leave]);
      expect(merged[0].isOnLeave, isFalse);
      expect(merged[1].isOnLeave, isTrue);
      expect(merged[1].activeLeave?.leaveId, 77);
    });
  });

  group('ResidentsNotifier State & Live Actions', () {
    test('loads, filters, marks rent paid, manages leave, and vacates', () async {
      final repo = _FakeResidentsRepository()
        ..residents = const [
          ResidentItemDto(
            occupantId: 1,
            propertyId: 7,
            fullName: 'Kiran Das',
            mobile: '9999900001',
            roomNumber: '101',
            bedNumber: 'B1',
            monthlyRent: 8000,
            pendingFee: 8000,
            feeStatus: 'Due',
          ),
          ResidentItemDto(
            occupantId: 2,
            propertyId: 7,
            fullName: 'Meera Nair',
            mobile: '9999900002',
            roomNumber: '102',
            bedNumber: 'B2',
            monthlyRent: 9000,
            pendingFee: 0,
            feeStatus: 'Paid',
          ),
        ]
        ..activeLeaves = const [
          ActiveLeaveDto(
            leaveId: 10,
            occupantId: 2,
            fromDate: '2026-12-01',
            toDate: '2026-12-10',
            reason: 'Home visit',
          ),
        ];

      final notifier = ResidentsNotifier(repository: repo);
      await notifier.loadResidents(propertyId: 7);

      expect(notifier.state.totalCount, 2);
      expect(notifier.state.dueCount, 1);
      expect(notifier.state.onLeaveCount, 1);
      expect(notifier.state.totalPendingAmount, 8000);

      notifier.selectFilter(ResidentFilter.rentDue);
      expect(notifier.state.filteredResidents.map((r) => r.occupantId), [1]);

      notifier.selectFilter(ResidentFilter.onLeave);
      expect(notifier.state.filteredResidents.map((r) => r.occupantId), [2]);

      notifier.selectFilter(ResidentFilter.all);
      notifier.setSearchQuery('kiran');
      expect(notifier.state.filteredResidents.length, 1);
      notifier.setSearchQuery('');

      final paidRes = await notifier.markFeeAsPaid(
        MarkFeePaidPayload(
          propertyId: 7,
          occupantId: 1,
          amount: 8000,
          paymentMode: 'UPI',
          paidDate: DateTime(2026, 12, 8),
        ),
      );
      expect(paidRes.isSuccess, isTrue);
      expect(repo.markPaidCalls, 1);
      expect(notifier.state.dueCount, 0);

      final returnRes = await notifier.markLeaveReturn(
        propertyId: 7,
        occupantId: 2,
        leaveId: 10,
      );
      expect(returnRes.isSuccess, isTrue);
      expect(repo.leaveReturnCalls, 1);
      expect(notifier.state.onLeaveCount, 0);

      final vacateRes = await notifier.checkoutResident(
        CheckoutResidentPayload(
          propertyId: 7,
          occupantId: 1,
          checkOutDate: DateTime(2026, 12, 8),
        ),
      );
      expect(vacateRes.isSuccess, isTrue);
      expect(repo.checkoutCalls, 1);
      expect(notifier.state.totalCount, 1);
    });
  });

  group('Archetype Routing & Nightly Tariff Computation', () {
    test('maps /residents and /bookings to Tab 1 and adapts Bookings vs Stays tab label per archetype', () {
      expect(calculateSelectedTabIndex('/residents'), 1);
      expect(calculateSelectedTabIndex('/bookings'), 1);
      expect(calculateSelectedTabIndex('/rooms'), 1);

      final hostelTabs = buildAdaptivePrimaryTabs(PropertyType.hostel);
      expect(hostelTabs.map((t) => t.label).toList(), [
        'Home',
        'Bookings',
        'Finance',
        'Ops',
      ]);
      expect(hostelTabs[1].route, '/bookings');

      final hotelTabs = buildAdaptivePrimaryTabs(PropertyType.hotel);
      expect(hotelTabs.map((t) => t.label).toList(), [
        'Home',
        'Stays',
        'Finance',
        'Ops',
      ]);
      expect(hotelTabs[1].route, '/bookings');
    });

    test('computes multi-night stay total for Hotel/Stay vs flat monthly rent for Hostel', () {
      final hotelPayload = CreateCheckInBookingPayload(
        propertyId: 2,
        roomId: 15,
        bedId: 0,
        checkInDate: DateTime(2026, 12, 10),
        expectedCheckOutDate: DateTime(2026, 12, 13),
        monthlyRent: 2500,
        securityDeposit: 1000,
        advancePaid: 2000,
        tenantName: 'Arjun',
        tenantPhone: '9876543210',
        bookingType: 'Nightly',
      );
      expect(hotelPayload.stayNights, 3);
      expect(hotelPayload.computedTariffTotal, 7500);
      expect(hotelPayload.toInsertBookingMap()['totalAmount'], 8500);
      expect(hotelPayload.toInsertBookingMap()['bookingType'], 'Nightly');

      final hostelPayload = CreateCheckInBookingPayload(
        propertyId: 1,
        roomId: 10,
        bedId: 3,
        checkInDate: DateTime(2026, 12, 10),
        monthlyRent: 8500,
        securityDeposit: 8500,
        advancePaid: 5000,
        tenantName: 'Nikhil',
        tenantPhone: '9876543211',
        bookingType: 'Monthly',
      );
      expect(hostelPayload.computedTariffTotal, 8500);
      expect(hostelPayload.toInsertBookingMap()['totalAmount'], 17000);
    });
  });
}
