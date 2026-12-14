import 'package:flutter/material.dart';

/// Immutable Enterprise Brand Configuration Model.
class BrandConfig {
  final String id;
  final String name;
  final String logoAsset;
  final Color primaryColor;
  final Color secondaryColor;
  final Color accentColor;
  final double cardRadius;
  final String fontFamily;

  const BrandConfig({
    required this.id,
    required this.name,
    required this.logoAsset,
    required this.primaryColor,
    required this.secondaryColor,
    required this.accentColor,
    this.cardRadius = 16.0,
    this.fontFamily = 'Inter',
  });
}
