import 'package:flutter_test/flutter_test.dart';
import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/adaptive/domain/entities/property_feature_config.dart';

void main() {
  group('PropertySubType & PropertyFeatureConfig', () {
    test('distinguishes Hostel vs PG vs Hotel vs Tourist Stay with distinct 3D assets', () {
      expect(PropertySubType.fromString('Hostel'), PropertySubType.hostel);
      expect(PropertySubType.fromString('PG / Co-Living'), PropertySubType.pg);
      expect(PropertySubType.fromString('Hotel'), PropertySubType.hotel);
      expect(PropertySubType.fromString('Tourist Stay / Tent'), PropertySubType.stay);

      expect(PropertySubType.hostel.asset3dPath, 'assets/images/property/hostel_3d.jpg');
      expect(PropertySubType.pg.asset3dPath, 'assets/images/property/pg_3d.jpg');
      expect(PropertySubType.hotel.asset3dPath, 'assets/images/property/hotel_3d.jpg');
      expect(PropertySubType.stay.asset3dPath, 'assets/images/property/stay_3d.jpg');

      expect(PropertySubType.hostel.archetype, PropertyType.hostel);
      expect(PropertySubType.pg.archetype, PropertyType.hostel);
      expect(PropertySubType.hotel.archetype, PropertyType.hotel);
      expect(PropertySubType.stay.archetype, PropertyType.stay);
    });

    test('provides distinct default modules for Hostel vs PG vs Hotel vs Tourist Stay', () {
      final hostel = PropertyFeatureConfig.defaultsForSubType(PropertySubType.hostel);
      expect(hostel.bedMap, isTrue);
      expect(hostel.monthlyRent, isTrue);
      expect(hostel.messFood, isTrue);
      expect(hostel.leaveTracker, isTrue);
      expect(hostel.nightlyBookings, isFalse);

      final pg = PropertyFeatureConfig.defaultsForSubType(PropertySubType.pg);
      expect(pg.bedMap, isTrue);
      expect(pg.monthlyRent, isTrue);
      expect(pg.messFood, isFalse);
      expect(pg.housekeeping, isTrue);

      final hotel = PropertyFeatureConfig.defaultsForSubType(PropertySubType.hotel);
      expect(hotel.wholeRoomBoard, isTrue);
      expect(hotel.nightlyBookings, isTrue);
      expect(hotel.gstInvoices, isTrue);
      expect(hotel.bedMap, isFalse);

      final stay = PropertyFeatureConfig.defaultsForSubType(PropertySubType.stay);
      expect(stay.wholeRoomBoard, isTrue);
      expect(stay.nightlyBookings, isTrue);
      expect(stay.activityAddons, isTrue);
    });

    test('applies Super Admin JSON feature overrides and falls back safely on bad JSON', () {
      const overrideJson = '{"subType":"pg","messFood":true,"leaveTracker":false,"whatsappReminders":false}';
      final parsed = PropertyFeatureConfig.fromJsonString(
        overrideJson,
        fallbackTypeName: 'Hostel',
      );
      expect(parsed.subType, PropertySubType.pg);
      expect(parsed.messFood, isTrue);
      expect(parsed.leaveTracker, isFalse);
      expect(parsed.whatsappReminders, isFalse);
      expect(parsed.bedMap, isTrue);

      final fallback = PropertyFeatureConfig.fromJsonString(
        '{malformed',
        fallbackTypeName: 'Hotel',
      );
      expect(fallback.subType, PropertySubType.hotel);
      expect(fallback.nightlyBookings, isTrue);
    });
  });
}
