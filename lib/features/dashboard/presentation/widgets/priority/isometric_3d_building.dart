import 'package:flutter/material.dart';

import '../../../../../core/adaptive/domain/entities/property_feature_config.dart';
import '../../../../../core/render3d/property_3d_view.dart';
import '../../../../../core/render3d/property_models.dart';

/// Interactive 360-degree rotating 3D architectural model for the Dashboard hero.
///
/// Renders each DormIn archetype (Hostel, Hotel, PG / Co-Living, Tourist Stay)
/// with dedicated pure-Flutter 3D geometry, studio lighting, depth-sorted
/// balconies/foliage/glass, soft cast shadows, slow continuous 360° turntable
/// rotation, and effortless swipe-to-orbit + tap-to-manage interaction.
class InteractiveIsometric3DBuilding extends StatelessWidget {
  final PropertySubType subType;
  final int floorCount;
  final double height;
  final VoidCallback onTap;
  final Duration rotationPeriod;
  final bool autoRotate;

  const InteractiveIsometric3DBuilding({
    super.key,
    required this.subType,
    this.floorCount = 3,
    this.height = 176,
    required this.onTap,
    this.rotationPeriod = const Duration(seconds: 26),
    this.autoRotate = true,
  });

  @override
  Widget build(BuildContext context) {
    return Property3DView(
      model: PropertyModels.forSubType(subType),
      height: height,
      rotationPeriod: rotationPeriod,
      autoRotate: autoRotate,
      onTap: onTap,
    );
  }
}
