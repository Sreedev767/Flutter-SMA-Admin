import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../adaptive/domain/entities/property_feature_config.dart';
import '../../design/design.dart';
import '../foundation/colors/app_colors.dart';
import '../foundation/shapes/app_shapes.dart';

/// Unified Profile-inspired typography & spacing rhythm shared across DormIn screens.
abstract final class AppPageLayout {
  static const double horizontalPadding = 20;
  static const double sectionSpacing = 28;
  static const double itemSpacing = 14;

  static const EdgeInsets pagePadding = EdgeInsets.fromLTRB(
    horizontalPadding,
    16,
    horizontalPadding,
    40,
  );

  static TextStyle pageTitle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.6,
      height: 1.15,
      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );
  }

  static TextStyle sectionTitle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 21,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.35,
      height: 1.25,
      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );
  }

  static TextStyle rowTitle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      letterSpacing: -0.2,
      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );
  }

  static TextStyle rowSubtitle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextStyle(
      fontSize: 13.5,
      fontWeight: FontWeight.w400,
      height: 1.35,
      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
    );
  }

  static Widget hairlineDivider(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Divider(
      height: 1,
      thickness: 1,
      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
    );
  }
}

/// Studio-lit Uber-style minimalist 3D architectural render container.
class Property3DThumb extends StatelessWidget {
  final String assetPath;
  final double size;
  final double radius;
  final bool isSelected;
  final IconData fallbackIcon;

  const Property3DThumb({
    super.key,
    required this.assetPath,
    this.size = 56,
    this.radius = 14,
    this.isSelected = false,
    this.fallbackIcon = CupertinoIcons.building_2_fill,
  });

  factory Property3DThumb.forSubType(
    PropertySubType subType, {
    Key? key,
    double size = 56,
    double radius = 14,
    bool isSelected = false,
  }) {
    return Property3DThumb(
      key: key,
      assetPath: subType.asset3dPath,
      size: size,
      radius: radius,
      isSelected: isSelected,
      fallbackIcon: switch (subType) {
        PropertySubType.hostel => CupertinoIcons.bed_double_fill,
        PropertySubType.pg => CupertinoIcons.building_2_fill,
        PropertySubType.hotel => CupertinoIcons.house_fill,
        PropertySubType.stay => CupertinoIcons.compass_fill,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final backgroundColor = isSelected ? c.brandContainer : c.surfaceSecondary;
    final borderColor = isSelected ? c.brandPrimary : c.divider;
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final cacheExtent = (size * dpr).round().clamp(32, 360);

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: AppShapes.decoration(
        color: backgroundColor,
        radius: radius,
        borderColor: borderColor,
        borderWidth: isSelected ? 1.5 : 1,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        cacheHeight: cacheExtent,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) => Center(
          child: Icon(
            fallbackIcon,
            size: size * 0.42,
            color: isSelected ? c.brandPrimary : c.textSecondary,
          ),
        ),
      ),
    );
  }
}
