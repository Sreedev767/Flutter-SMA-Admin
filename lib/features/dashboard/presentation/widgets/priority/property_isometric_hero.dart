import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../../../../core/adaptive/domain/entities/property_feature_config.dart';
import '../../../../../core/design/design.dart';

/// Static, zero-ticker isometric property hero illustration for the Home
/// dashboard's right-half showcase slot (`STEP 3a-2`).
///
/// Performance guarantees:
/// - **Zero** `Ticker`s, **zero** `AnimationController`s, and **zero**
///   continuous repaints while Home is idle.
/// - Decodes and caches the transparent PNG at display-pixel resolution
///   (`cacheHeight`) via [ResizeImage] + [precacheImage] once per archetype/DPR.
/// - Wrapped in a [RepaintBoundary] so scrolling never re-rasterizes the hero.
/// - Preserves the exact `200dp` vertical slot footprint (`184dp` image + `8dp`
///   vertical breathing room) of the previous 3D hero + caption so swapping
///   causes zero layout shift.
class PropertyIsometricHero extends StatefulWidget {
  /// Default outer slot height matching the former `184dp` 3D canvas + `2dp`
  /// gap + `14dp` caption line (`200dp` total, zero layout shift).
  static const double kDefaultSlotHeight = 200.0;

  /// Visual height of the isometric illustration inside the slot.
  static const double kDefaultImageHeight = 184.0;

  final PropertySubType subType;
  final double height;
  final double imageHeight;
  final VoidCallback onTap;

  /// Optional override strictly for verifying fallback error UI in tests.
  @visibleForTesting
  final String? assetPathOverride;

  const PropertyIsometricHero({
    super.key,
    required this.subType,
    required this.onTap,
    this.height = kDefaultSlotHeight,
    this.imageHeight = kDefaultImageHeight,
    this.assetPathOverride,
  });

  String get resolvedAssetPath => assetPathOverride ?? subType.asset3dPath;

  @override
  State<PropertyIsometricHero> createState() => _PropertyIsometricHeroState();
}

class _PropertyIsometricHeroState extends State<PropertyIsometricHero> {
  String? _precachedKey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheCurrentAsset();
  }

  @override
  void didUpdateWidget(covariant PropertyIsometricHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resolvedAssetPath != widget.resolvedAssetPath ||
        oldWidget.imageHeight != widget.imageHeight) {
      _precacheCurrentAsset();
    }
  }

  void _precacheCurrentAsset() {
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final targetCacheHeight = (widget.imageHeight * dpr).round().clamp(64, 900);
    final key = '${widget.resolvedAssetPath}@$targetCacheHeight';
    if (_precachedKey == key) return;
    _precachedKey = key;

    final provider = ResizeImage.resizeIfNeeded(
      null,
      targetCacheHeight,
      AssetImage(widget.resolvedAssetPath),
    );
    precacheImage(provider, context, onError: (_, _) {});
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final cacheHeight = (widget.imageHeight * dpr).round().clamp(64, 900);
    final label =
        '${widget.subType.displayLabel} property illustration. Tap to open Property Setup Hub';

    return Semantics(
      button: true,
      image: true,
      label: label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          key: const Key('property_isometric_hero_tap'),
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onTap();
          },
          child: SizedBox(
            height: widget.height,
            width: double.infinity,
            child: Center(
              child: RepaintBoundary(
                child: Image.asset(
                  widget.resolvedAssetPath,
                  key: Key('property_isometric_hero_img_${widget.subType.name}'),
                  height: widget.imageHeight,
                  fit: BoxFit.contain,
                  cacheHeight: cacheHeight,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (ctx, error, stackTrace) =>
                      _HeroFallbackPlaceholder(
                        subType: widget.subType,
                        height: widget.imageHeight,
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroFallbackPlaceholder extends StatelessWidget {
  final PropertySubType subType;
  final double height;

  const _HeroFallbackPlaceholder({
    required this.subType,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final icon = switch (subType) {
      PropertySubType.hostel => CupertinoIcons.bed_double_fill,
      PropertySubType.pg => CupertinoIcons.building_2_fill,
      PropertySubType.hotel => CupertinoIcons.house_fill,
      PropertySubType.stay => CupertinoIcons.compass_fill,
    };

    return Container(
      key: const Key('property_isometric_hero_fallback'),
      height: height * 0.82,
      width: height * 0.82,
      decoration: DesignRadii.decoration(
        color: c.surfaceSecondary,
        radius: DesignRadii.card,
        borderColor: c.divider,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: DesignRadii.decoration(
              color: c.brandContainer,
              radius: DesignRadii.tile,
              borderColor: c.brandBorder,
            ),
            child: Icon(icon, size: 26, color: c.brandPrimary),
          ),
          const SizedBox(height: DesignSpacing.s8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DesignSpacing.s8),
            child: Text(
              subType.displayLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: t.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: c.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
