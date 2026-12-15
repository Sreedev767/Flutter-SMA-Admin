import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../design.dart';

/// Focus corner/edge preset for the 3x pixel-inspection loupe.
enum CutoutZoomFocus {
  top('Top'),
  left('Left'),
  right('Right'),
  bottom('Bottom'),
  center('Center');

  final String label;
  const CutoutZoomFocus(this.label);

  Alignment get alignment => switch (this) {
    CutoutZoomFocus.top => Alignment.topCenter,
    CutoutZoomFocus.left => Alignment.centerLeft,
    CutoutZoomFocus.right => Alignment.centerRight,
    CutoutZoomFocus.bottom => Alignment.bottomCenter,
    CutoutZoomFocus.center => Alignment.center,
  };
}

class CutoutSpecimen {
  final String keyId;
  final String label;
  final String assetPath;
  final String dimensions;
  final String fileSize;
  final String edgeAuditNote;

  const CutoutSpecimen({
    required this.keyId,
    required this.label,
    required this.assetPath,
    required this.dimensions,
    required this.fileSize,
    required this.edgeAuditNote,
  });
}

/// Debug-only Isometric PNG Cut-Out Inspection Gallery (`STEP 3a-2`, Sub-step 1).
///
/// Renders all 4 transparent archetype PNGs (`hostel`, `pg`, `hotel`, `stay`)
/// on BOTH the Light Hero surface (`#FFFFFF`) and the Pure OLED Dark Hero
/// surface (`#1C1C1E`), at both `1x` (exact `184dp` hero height) and zoomed
/// `3x` (crisp nearest-neighbor pixels so any halos, jaggies, or white fringes
/// are immediately visible).
///
/// Strictly guarded by [kDebugMode] — returns [SizedBox.shrink] in release
/// builds. Does NOT wire the PNGs into `DashboardPage` yet.
class IsometricCutoutPreviewPage extends StatefulWidget {
  const IsometricCutoutPreviewPage({super.key});

  static const List<CutoutSpecimen> specimens = <CutoutSpecimen>[
    CutoutSpecimen(
      keyId: 'hostel',
      label: 'Hostel',
      assetPath: 'assets/images/property/hostel_3d.png',
      dimensions: '706 × 775 px',
      fileSize: '552 KB',
      edgeAuditNote:
          'Outer silhouette, roof parapet, balconies & stone base are crisp with zero floor shadow or white halo. Note: open balcony glass panes carry baked studio highlight from the source JPG.',
    ),
    CutoutSpecimen(
      keyId: 'pg',
      label: 'PG / Co-Living',
      assetPath: 'assets/images/property/pg_3d.png',
      dimensions: '753 × 897 px',
      fileSize: '841 KB',
      edgeAuditNote:
          'Left/right walls, penthouse & bottom V-corner are clean and shadow-free. Rooftop tree leaves are decontaminated for OLED Dark; tiny enclosed sky peeks inside far-corner recessed balconies remain daylight-white from the JPG.',
    ),
    CutoutSpecimen(
      keyId: 'hotel',
      label: 'Hotel',
      assetPath: 'assets/images/property/hotel_3d.png',
      dimensions: '432 × 845 px',
      fileSize: '376 KB',
      edgeAuditNote:
          'Cleanest architectural cutout — roof parapet, vertical stone pillars, bronze fins, canopy & bottom base V-edges are razor-sharp on both #FFFFFF and #1C1C1E.',
    ),
    CutoutSpecimen(
      keyId: 'stay',
      label: 'Tourist Stay',
      assetPath: 'assets/images/property/stay_3d.png',
      dimensions: '887 × 597 px',
      fileSize: '613 KB',
      edgeAuditNote:
          'Circular concrete plinth rim, geodesic dome, cabin siding & bush between dome and cabin are clean and shadow-free. Slight 1px soft pixelation on fine bush tips is visible only at 3x zoom (lossy JPG source).',
    ),
  ];

  @override
  State<IsometricCutoutPreviewPage> createState() =>
      _IsometricCutoutPreviewPageState();
}

class _IsometricCutoutPreviewPageState
    extends State<IsometricCutoutPreviewPage> {
  CutoutZoomFocus _zoomFocus = CutoutZoomFocus.bottom;
  bool _useNearestZoom = true;

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) {
      return const SizedBox.shrink();
    }

    final darkTheme = AppTheme.darkTheme();
    final lightColors = DesignColorTokens.light();
    final darkColors = DesignColorTokens.dark();

    return Theme(
      data: darkTheme,
      child: CupertinoTheme(
        data: MaterialBasedCupertinoThemeData(materialTheme: darkTheme),
        child: Builder(
          builder: (ctx) {
            final c = ctx.designColors;
            final t = ctx.designText;
            final canPop = Navigator.of(context).canPop();

            return Scaffold(
              key: const Key('isometric_cutout_preview_page'),
              backgroundColor: c.background,
              appBar: DrillDownHeader(
                title: 'Isometric Cut-Outs Preview',
                subtitle: 'STEP 3a-2 · Light (#FFFFFF) & OLED Dark (#1C1C1E) · 1x & 3x',
                showBack: canPop,
                onBack: canPop ? () => Navigator.of(context).pop() : null,
              ),
              body: Column(
                children: [
                  // Sticky 3x zoom edge selector bar
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: DesignSpacing.s16,
                      vertical: DesignSpacing.s12,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface,
                      border: Border(bottom: BorderSide(color: c.divider)),
                    ),
                    child: MaxWidthContainer.data(
                      applyHorizontalGutter: false,
                      child: Wrap(
                        spacing: DesignSpacing.s12,
                        runSpacing: DesignSpacing.s8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Wrap(
                            spacing: DesignSpacing.s8,
                            runSpacing: DesignSpacing.s8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                '3x Edge Focus:',
                                style: t.labelCompact.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                              ...CutoutZoomFocus.values.map((focus) {
                                final selected = _zoomFocus == focus;
                                return ChoiceChip(
                                  key: Key('cutout_focus_${focus.name}'),
                                  label: Text(focus.label),
                                  selected: selected,
                                  onSelected: (_) =>
                                      setState(() => _zoomFocus = focus),
                                  selectedColor: c.brandContainer,
                                  backgroundColor: c.surfaceSecondary,
                                  side: BorderSide(
                                    color: selected
                                        ? c.brandPrimary
                                        : c.divider,
                                  ),
                                  labelStyle: t.labelCompact.copyWith(
                                    color: selected
                                        ? c.brandText
                                        : c.textPrimary,
                                  ),
                                );
                              }),
                            ],
                          ),
                          AppButton(
                            key: const Key('cutout_filter_toggle'),
                            label: _useNearestZoom
                                ? '3x Filter: Raw Pixels'
                                : '3x Filter: Smooth',
                            variant: AppButtonVariant.secondary,
                            size: AppButtonSize.compact,
                            onPressed: () => setState(
                              () => _useNearestZoom = !_useNearestZoom,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        vertical: DesignSpacing.s20,
                      ),
                      child: MaxWidthContainer.data(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (
                              int i = 0;
                              i < IsometricCutoutPreviewPage.specimens.length;
                              i++
                            ) ...[
                              _SpecimenCard(
                                specimen:
                                    IsometricCutoutPreviewPage.specimens[i],
                                lightSurface: lightColors.surface, // #FFFFFF
                                darkSurface: darkColors.surface, // #1C1C1E
                                zoomFocus: _zoomFocus,
                                filterQuality: _useNearestZoom
                                    ? FilterQuality.none
                                    : FilterQuality.medium,
                              ),
                              if (i <
                                  IsometricCutoutPreviewPage.specimens.length -
                                      1)
                                const SizedBox(height: DesignSpacing.s20),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SpecimenCard extends StatelessWidget {
  final CutoutSpecimen specimen;
  final Color lightSurface;
  final Color darkSurface;
  final CutoutZoomFocus zoomFocus;
  final FilterQuality filterQuality;

  const _SpecimenCard({
    required this.specimen,
    required this.lightSurface,
    required this.darkSurface,
    required this.zoomFocus,
    required this.filterQuality,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return AppCard(
      key: Key('cutout_card_${specimen.keyId}'),
      padding: const EdgeInsets.all(DesignSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      specimen.label,
                      style: t.title.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${specimen.assetPath} · ${specimen.dimensions} · ${specimen.fileSize}',
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignSpacing.s16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 720;
              final panels = <Widget>[
                _SurfacePreviewTile(
                  key: Key('cutout_${specimen.keyId}_light_1x'),
                  badge: 'LIGHT #FFFFFF · 1x (184dp)',
                  surfaceColor: lightSurface,
                  badgeBg: c.surfaceInverse,
                  badgeFg: c.textInverse,
                  child: Center(
                    child: Image.asset(
                      specimen.assetPath,
                      height: 184,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                      semanticLabel: '${specimen.label} cutout on light at 1x',
                    ),
                  ),
                ),
                _SurfacePreviewTile(
                  key: Key('cutout_${specimen.keyId}_dark_1x'),
                  badge: 'OLED DARK #1C1C1E · 1x (184dp)',
                  surfaceColor: darkSurface,
                  badgeBg: c.surfaceElevated,
                  badgeFg: c.textPrimary,
                  child: Center(
                    child: Image.asset(
                      specimen.assetPath,
                      height: 184,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                      semanticLabel: '${specimen.label} cutout on dark at 1x',
                    ),
                  ),
                ),
                _SurfacePreviewTile(
                  key: Key('cutout_${specimen.keyId}_light_3x'),
                  badge: 'LIGHT #FFFFFF · 3x (${zoomFocus.label})',
                  surfaceColor: lightSurface,
                  badgeBg: c.surfaceInverse,
                  badgeFg: c.textInverse,
                  child: _ZoomedEdgeViewport(
                    assetPath: specimen.assetPath,
                    alignment: zoomFocus.alignment,
                    filterQuality: filterQuality,
                    semanticsLabel:
                        '${specimen.label} cutout on light zoomed 3x',
                  ),
                ),
                _SurfacePreviewTile(
                  key: Key('cutout_${specimen.keyId}_dark_3x'),
                  badge: 'OLED DARK #1C1C1E · 3x (${zoomFocus.label})',
                  surfaceColor: darkSurface,
                  badgeBg: c.surfaceElevated,
                  badgeFg: c.textPrimary,
                  child: _ZoomedEdgeViewport(
                    assetPath: specimen.assetPath,
                    alignment: zoomFocus.alignment,
                    filterQuality: filterQuality,
                    semanticsLabel:
                        '${specimen.label} cutout on dark zoomed 3x',
                  ),
                ),
              ];

              if (isWide) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: panels[0]),
                        const SizedBox(width: DesignSpacing.s12),
                        Expanded(child: panels[1]),
                      ],
                    ),
                    const SizedBox(height: DesignSpacing.s12),
                    Row(
                      children: [
                        Expanded(child: panels[2]),
                        const SizedBox(width: DesignSpacing.s12),
                        Expanded(child: panels[3]),
                      ],
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  for (int i = 0; i < panels.length; i++) ...[
                    panels[i],
                    if (i < panels.length - 1)
                      const SizedBox(height: DesignSpacing.s12),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: DesignSpacing.s12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(DesignSpacing.s12),
            decoration: DesignRadii.decoration(
              color: c.surfaceSecondary,
              radius: DesignRadii.chip,
              borderColor: c.divider,
            ),
            child: Text(
              specimen.edgeAuditNote,
              style: t.caption.copyWith(color: c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _SurfacePreviewTile extends StatelessWidget {
  final String badge;
  final Color surfaceColor;
  final Color badgeBg;
  final Color badgeFg;
  final Widget child;

  const _SurfacePreviewTile({
    super.key,
    required this.badge,
    required this.surfaceColor,
    required this.badgeBg,
    required this.badgeFg,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    return ClipRRect(
      borderRadius: DesignRadii.tileBorderRadius,
      child: Container(
        height: 224,
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: DesignRadii.tileBorderRadius,
          border: Border.all(color: c.border),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: child),
            Positioned(
              left: DesignSpacing.s8,
              top: DesignSpacing.s8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignSpacing.s8,
                  vertical: DesignSpacing.s4,
                ),
                decoration: BoxDecoration(
                  color: badgeBg.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(DesignSpacing.s8),
                ),
                child: Text(
                  badge,
                  style: t.caption.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: badgeFg,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Interactive 3x loupe anchored at [alignment] with drag/pinch pan so every
/// edge pixel can be inspected on both Light and OLED Dark hero surfaces.
class _ZoomedEdgeViewport extends StatelessWidget {
  final String assetPath;
  final Alignment alignment;
  final FilterQuality filterQuality;
  final String semanticsLabel;

  const _ZoomedEdgeViewport({
    required this.assetPath,
    required this.alignment,
    required this.filterQuality,
    required this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: InteractiveViewer(
        minScale: 1.0,
        maxScale: 4.0,
        child: Transform.scale(
          scale: 3.0,
          alignment: alignment,
          child: Center(
            child: Image.asset(
              assetPath,
              height: 184,
              fit: BoxFit.contain,
              filterQuality: filterQuality,
              semanticLabel: semanticsLabel,
            ),
          ),
        ),
      ),
    );
  }
}
