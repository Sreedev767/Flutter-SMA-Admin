import 'package:flutter/material.dart';
import 'brand_config.dart';

/// Registry of Standard Enterprise Brand Configurations.
abstract class BrandRegistry {
  static const BrandConfig dorminBrand = BrandConfig(
    id: 'dormin',
    name: 'DormIn',
    logoAsset: 'assets/images/property/workspace_3d.jpg',
    primaryColor: Color(0xFFE11D48),
    secondaryColor: Color(0xFFBE123C),
    accentColor: Color(0xFF0F172A),
    cardRadius: 20.0,
  );

  static const BrandConfig hotelEdition = BrandConfig(
    id: 'hotel',
    name: 'DormIn Hotel Edition',
    logoAsset: 'assets/images/property/hotel_3d.jpg',
    primaryColor: Color(0xFF0F172A),
    secondaryColor: Color(0xFF334155),
    accentColor: Color(0xFFD4A046),
    cardRadius: 16.0,
  );

  static const BrandConfig hostelEdition = BrandConfig(
    id: 'hostel',
    name: 'DormIn Hostel Edition',
    logoAsset: 'assets/images/property/hostel_3d.jpg',
    primaryColor: Color(0xFFE11D48),
    secondaryColor: Color(0xFFBE123C),
    accentColor: Color(0xFF059669),
    cardRadius: 20.0,
  );

  static const BrandConfig corporateEdition = BrandConfig(
    id: 'corporate',
    name: 'DormIn Stay Edition',
    logoAsset: 'assets/images/property/stay_3d.jpg',
    primaryColor: Color(0xFFE11D48),
    secondaryColor: Color(0xFF0F172A),
    accentColor: Color(0xFF0EA5E9),
    cardRadius: 16.0,
  );

  static List<BrandConfig> get allBrands => [
        dorminBrand,
        hotelEdition,
        hostelEdition,
        corporateEdition,
      ];
}
