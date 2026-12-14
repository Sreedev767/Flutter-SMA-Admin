import 'dart:math' as math;
import 'dart:ui';

import '../adaptive/domain/entities/property_feature_config.dart';
import 'mesh3d.dart';

/// Cached, studio-grade pure-Flutter 3D architectural models matching the four
/// canonical DormIn property archetypes:
///   1. Hostel (`hostel_3d.jpg`)
///   2. Hotel (`hotel_3d.jpg`)
///   3. PG / Co-Living (`pg_3d.jpg`)
///   4. Tourist Stay (`stay_3d.jpg`)
///
/// Every wall-hosted window/door is authored as a `Poly.kids` decal on its
/// exact wall panel (zero painter-sort clipping at any 360° angle), and all
/// 4 sides are complete for continuous smooth turntable rotation.
class PropertyModels {
  PropertyModels._();

  static final Map<PropertySubType, Model3D> _cache = {};

  static Model3D forSubType(PropertySubType subType) {
    return _cache.putIfAbsent(subType, () {
      return switch (subType) {
        PropertySubType.hostel => _buildHostel(),
        PropertySubType.hotel => _buildHotel(),
        PropertySubType.pg => _buildPg(),
        PropertySubType.stay => _buildStay(),
      };
    });
  }

  /// Helper: adds a flat wall panel with zero-clipping window decals attached
  /// directly as `kids` so painter sorting can NEVER slice a window.
  static void _wallWithPairedWindow(
    MeshBuilder b,
    Facade f, {
    required double panelU0,
    required double panelU1,
    required double panelV0,
    required double panelV1,
    required double winU0,
    required double winU1,
    required double winV0,
    required double winV1,
    required Mat wallMat,
    required Mat frameMat,
    required Mat glassMat,
    Mat? sillMat,
    double d = 0.0,
    bool centerMullion = true,
    bool horizontalTransom = false,
  }) {
    final host = b.fCell(f, panelU0, panelU1, panelV0, panelV1, wallMat, d: d);
    b.fKid(host, f, winU0, winU1, winV0, winV1, frameMat, d: d + 0.004);
    const pad = 0.038;
    if (centerMullion) {
      final mid = (winU0 + winU1) * 0.5;
      const mul = 0.018;
      b.fKid(host, f, winU0 + pad, mid - mul, winV0 + pad, winV1 - pad,
          glassMat,
          d: d + 0.008);
      b.fKid(host, f, mid + mul, winU1 - pad, winV0 + pad, winV1 - pad,
          glassMat,
          d: d + 0.008);
    } else {
      b.fKid(host, f, winU0 + pad, winU1 - pad, winV0 + pad, winV1 - pad,
          glassMat,
          d: d + 0.008);
    }
    if (horizontalTransom) {
      final tv = winV0 + (winV1 - winV0) * 0.36;
      b.fKid(host, f, winU0 + pad, winU1 - pad, tv, tv + 0.022, frameMat,
          d: d + 0.010);
    }
    if (sillMat != null) {
      b.fKid(host, f, winU0, winU1, winV0, winV0 + 0.024, sillMat,
          d: d + 0.010);
    }
  }

  // ===========================================================================
  // 1. HOSTEL — 4-story crisp white stucco block with cantilevered teak louver
  //    balconies, glass balustrades, wood pergolas, raised glazed stair core,
  //    wood-clad entrance canopy & stone-paved plinth with potted plants.
  // ===========================================================================
  static Model3D _buildHostel() {
    final b = MeshBuilder(maxCell: 0.44);

    // Exact studio-matched palette from hostel_3d.jpg
    const stucco = Mat(Color(0xFFF6F4F0));
    const stuccoRoof = Mat(Color(0xFFEFECE6));
    const slabWhite = Mat(Color(0xFFFAF9F6));
    const deckOak = Mat(Color(0xFFD5AB7E));
    const teakWood = Mat(Color(0xFFBE7F48));
    const teakDark = Mat(Color(0xFFA56B39));
    const pergolaWood = Mat(Color(0xFFCE9159));
    const frameDark = Mat(Color(0xFF3A3E44));
    const sillDark = Mat(Color(0xFF2B2E33));
    const windowGlow = Mat(Color(0xFFF6E3BC), unlit: true);
    const stairGlass = Mat(Color(0xFFDCD8CE));
    const stairGlow = Mat(Color(0xFFEFE6D4), unlit: true);
    const canopyGrey = Mat(Color(0xFFE0DCD4));
    const stepStone = Mat(Color(0xFFE6E1D7));
    const glassRail = Mat(
      Color(0x4CB9C8D2),
      doubleSided: true,
      edge: 0.26,
      edgeDarken: 0.72,
    );
    const railMetal = Mat(Color(0xFF93999F));

    const double plinthH = 0.14;
    const double hx = 1.62; // Front-right (+Z) width = 3.24
    const double hz = 1.32; // Front-left (-X) depth = 2.64
    const double storyH = 0.86;
    const int stories = 4;
    final double wallTop = plinthH + stories * storyH; // 3.58
    final double parapetTop = wallTop + 0.22; // 3.80

    // 1. Stone-paved plinth (ground: true) + base contact shadow
    const double px = hx + 0.42;
    const double pz = hz + 0.42;
    b.box(
      -px,
      px,
      0.0,
      plinthH,
      -pz,
      pz,
      side: const Mat(Color(0xFFC2B8A7)),
      top: const Mat(Color(0xFFD5CBB8)),
      ground: true,
      cell: 0.52,
    );
    b.baseShadows.add([
      V3(-px, 0, -pz),
      V3(px, 0, -pz),
      V3(px, 0, pz),
      V3(-px, 0, pz),
    ]);

    // Natural cobblestone / flagstone paving variation on perimeter walkway
    final stoneTones = [
      const Color(0xFFD8CEBC),
      const Color(0xFFCBC0AC),
      const Color(0xFFC4B7A2),
      const Color(0xFFE0D7C6),
    ];
    var stoneIdx = 0;
    for (var ix = 0; ix < 11; ix++) {
      for (var iz = 0; iz < 9; iz++) {
        final sx0 = -px + ix * (2 * px / 11);
        final sx1 = sx0 + (2 * px / 11) - 0.025;
        final sz0 = -pz + iz * (2 * pz / 9);
        final sz1 = sz0 + (2 * pz / 9) - 0.025;
        if (sx0 > -hx + 0.05 &&
            sx1 < hx - 0.05 &&
            sz0 > -hz + 0.05 &&
            sz1 < hz - 0.05) {
          continue;
        }
        final col =
            stoneTones[(stoneIdx * 7 + ix * 3 + iz) % stoneTones.length];
        b.poly(
          [
            V3(sx0, plinthH + 0.003, sz0),
            V3(sx1, plinthH + 0.003, sz0),
            V3(sx1, plinthH + 0.003, sz1),
            V3(sx0, plinthH + 0.003, sz1),
          ],
          V3.up,
          Mat(col, edge: 0.14, edgeDarken: 0.65),
          ground: true,
        );
        stoneIdx++;
      }
    }

    // 2. Main building shadow volume + flat roof deck (walls built cleanly per
    //    bay below so window decals NEVER clip with wall cells!)
    b.shadows.add([
      V3(-hx, plinthH, -hz),
      V3(hx, plinthH, -hz),
      V3(hx, plinthH, hz),
      V3(-hx, plinthH, hz),
      V3(-hx, parapetTop, -hz),
      V3(hx, parapetTop, -hz),
      V3(hx, parapetTop, hz),
      V3(-hx, parapetTop, hz),
    ]);
    // Recessed flat roof slab
    b.face(
      V3(-hx, wallTop, -hz),
      V3(hx * 2, 0, 0),
      V3(0, 0, hz * 2),
      V3.up,
      stuccoRoof,
      cell: 0.60,
    );
    // Crisp white roof perimeter parapet walls
    const double pw = 0.15;
    b.box(-hx, hx, wallTop, parapetTop, -hz, -hz + pw,
        side: stucco, top: slabWhite);
    b.box(-hx, hx, wallTop, parapetTop, hz - pw, hz,
        side: stucco, top: slabWhite);
    b.box(-hx, -hx + pw, wallTop, parapetTop, -hz + pw, hz - pw,
        side: stucco, top: slabWhite);
    b.box(hx - pw, hx, wallTop, parapetTop, -hz + pw, hz - pw,
        side: stucco, top: slabWhite);

    // 3. Raised Central Stairwell Tower on Front-Right (+Z)
    const double stHalfW = 0.35;
    const double stDepth = 0.24;
    final double stTop = parapetTop + 0.34;
    final double stH = stTop - plinthH;
    // Left, right, back, and top of stairwell core (front face built with window kids!)
    b.face(V3(-stHalfW, plinthH, hz - 0.02), const V3(0, 0, stDepth + 0.02),
        V3.up * (stH - 0.10), const V3(-1, 0, 0), stucco,
        cell: 0.45);
    b.face(V3(stHalfW, plinthH, hz + stDepth), const V3(0, 0, -(stDepth + 0.02)),
        V3.up * (stH - 0.10), const V3(1, 0, 0), stucco,
        cell: 0.45);
    b.face(V3(stHalfW, plinthH, hz - 0.02), const V3(-stHalfW * 2, 0, 0),
        V3.up * (stH - 0.10), const V3(0, 0, -1), stucco,
        cell: 0.45);
    b.face(V3(-stHalfW, stTop - 0.10, hz - 0.02), const V3(stHalfW * 2, 0, 0),
        const V3(0, 0, stDepth + 0.02), V3.up, stuccoRoof);
    b.shadows.add([
      V3(-stHalfW, plinthH, hz),
      V3(stHalfW, plinthH, hz),
      V3(stHalfW, plinthH, hz + stDepth),
      V3(-stHalfW, plinthH, hz + stDepth),
      V3(-stHalfW, stTop, hz),
      V3(stHalfW, stTop, hz),
      V3(stHalfW, stTop, hz + stDepth),
      V3(-stHalfW, stTop, hz + stDepth),
    ]);
    // Stairwell rooftop parapet rim
    const double stRim = 0.085;
    b.box(-stHalfW, stHalfW, stTop - 0.10, stTop, hz - 0.02, hz - 0.02 + stRim,
        side: stucco, top: slabWhite);
    b.box(-stHalfW, stHalfW, stTop - 0.10, stTop, hz + stDepth - stRim,
        hz + stDepth,
        side: stucco, top: slabWhite);
    b.box(-stHalfW, -stHalfW + stRim, stTop - 0.10, stTop, hz - 0.02 + stRim,
        hz + stDepth - stRim,
        side: stucco, top: slabWhite);
    b.box(stHalfW - stRim, stHalfW, stTop - 0.10, stTop, hz - 0.02 + stRim,
        hz + stDepth - stRim,
        side: stucco, top: slabWhite);

    // Front face of stairwell: lower solid strip + upper single wall host with
    // full-height 4-story glazed stairwell slit as `kids` (100% glitch-free!)
    final stairFace = Facade(
      V3(-stHalfW, plinthH, hz + stDepth),
      const V3(1, 0, 0),
      const V3(0, 0, 1),
      stHalfW * 2,
      stH,
    );
    // Lower ground entry backing panel
    b.fCell(stairFace, 0, stHalfW * 2, 0, 0.88, stucco);
    // Upper stairwell panel hosting the full-height glazed stair slit as kids
    final stairUpperWall =
        b.fCell(stairFace, 0, stHalfW * 2, 0.88, stH - 0.10, stucco);
    const double sw0 = stHalfW - 0.145;
    const double sw1 = stHalfW + 0.145;
    const double sv0 = 0.96;
    final double sv1 = stH - 0.22;
    b.fKid(stairUpperWall, stairFace, sw0, sw1, sv0, sv1, frameDark, d: 0.006);
    const int stairPanes = 5;
    final paneH = (sv1 - sv0 - 0.08) / stairPanes;
    for (var i = 0; i < stairPanes; i++) {
      final pv0 = sv0 + 0.04 + i * paneH + 0.022;
      final pv1 = sv0 + 0.04 + (i + 1) * paneH - 0.022;
      b.fKid(
        stairUpperWall,
        stairFace,
        sw0 + 0.032,
        sw1 - 0.032,
        pv0,
        pv1,
        i.isEven ? stairGlow : stairGlass,
        d: 0.010,
      );
      b.fKid(
        stairUpperWall,
        stairFace,
        stHalfW - 0.010,
        stHalfW + 0.010,
        pv0,
        pv1,
        frameDark,
        d: 0.013,
      );
    }

    // 4. Ground-floor Wood-Clad Entrance Portal + Canopy + Steps on +Z center
    final entW0 = stHalfW - 0.36;
    final entW1 = stHalfW + 0.36;
    b.fBox(stairFace, entW0, entW0 + 0.21, 0.0, 0.78, 0.0, 0.16,
        side: teakWood, top: teakDark);
    b.fBox(stairFace, entW1 - 0.21, entW1, 0.0, 0.78, 0.0, 0.16,
        side: teakWood, top: teakDark);
    for (var s = 0; s < 4; s++) {
      final sxL = entW0 + 0.022 + s * 0.048;
      final sxR = entW1 - 0.194 + s * 0.048;
      b.fBox(stairFace, sxL, sxL + 0.024, 0.02, 0.77, 0.155, 0.185,
          side: pergolaWood, top: teakWood);
      b.fBox(stairFace, sxR, sxR + 0.024, 0.02, 0.77, 0.155, 0.185,
          side: pergolaWood, top: teakWood);
    }
    // Glazed entry door (built cleanly on recess backing)
    final doorBack = b.fCell(
      stairFace,
      entW0 + 0.21,
      entW1 - 0.21,
      0.02,
      0.76,
      frameDark,
      d: 0.05,
    );
    b.fKid(doorBack, stairFace, entW0 + 0.25, entW1 - 0.25, 0.06, 0.72,
        windowGlow,
        d: 0.055);
    b.fKid(doorBack, stairFace, stHalfW - 0.012, stHalfW + 0.012, 0.06, 0.72,
        frameDark,
        d: 0.059);
    // Projecting entrance canopy (grey top + wood trim fascia)
    b.fBox(stairFace, entW0 - 0.04, entW1 + 0.04, 0.76, 0.85, 0.0, 0.44,
        side: pergolaWood, top: canopyGrey, shadow: true);
    // Entrance concrete steps
    b.fBox(stairFace, entW0 - 0.02, entW1 + 0.02, 0.0, 0.09, 0.0, 0.28,
        side: stepStone, top: slabWhite);
    b.fBox(stairFace, entW0 - 0.02, entW1 + 0.02, 0.0, 0.045, 0.28, 0.46,
        side: stepStone, top: slabWhite);

    // Helper: add a signature Hostel cantilevered balcony bay on a Facade
    void addHostelBalcony({
      required Facade f,
      required double u0,
      required double u1,
      required int floor,
      required bool louverLeftFront,
      required bool louverRightFront,
      required bool louverLeftSide,
      required bool louverRightSide,
      required bool hasPergolaTop,
      double depth = 0.44,
    }) {
      final vBase = floor * storyH;
      final vTop = (floor + 1) * storyH;
      final isGround = floor == 0;
      final slabH = isGround ? 0.09 : 0.08;
      final railH = 0.34;

      // Story wall panel behind balcony with French glass door as `kids`!
      _wallWithPairedWindow(
        b,
        f,
        panelU0: u0,
        panelU1: u1,
        panelV0: vBase,
        panelV1: vTop,
        winU0: u0 + 0.14,
        winU1: u1 - 0.14,
        winV0: vBase + slabH,
        winV1: vTop - 0.10,
        wallMat: stucco,
        frameMat: frameDark,
        glassMat: windowGlow,
      );

      // Cantilevered white concrete slab + warm light-oak top deck
      b.fBox(f, u0, u1, vBase, vBase + slabH * 0.65, 0.0, depth,
          side: slabWhite, top: slabWhite, shadow: !isGround);
      b.fBox(f, u0 + 0.02, u1 - 0.02, vBase + slabH * 0.65, vBase + slabH,
          0.0, depth - 0.015,
          side: deckOak, top: deckOak);

      // Glass balustrade along front
      final gU0 = louverLeftFront ? (u0 + u1) * 0.5 : u0 + 0.02;
      final gU1 = louverRightFront ? (u0 + u1) * 0.5 : u1 - 0.02;
      if (gU1 - gU0 > 0.12) {
        final railY0 = vBase + slabH;
        final railY1 = railY0 + railH;
        b.face(
          f.pt(gU0, railY0, depth - 0.02),
          f.u * (gU1 - gU0),
          V3.up * railH,
          f.n,
          glassRail,
          depthBias: 0.02,
        );
        b.fBox(f, gU0, gU1, railY1 - 0.024, railY1 + 0.008, depth - 0.032,
            depth - 0.004,
            side: railMetal, top: deckOak);
      }

      // Open-side glass returns where no side louver exists
      if (!louverLeftSide) {
        final railY0 = vBase + slabH;
        final railY1 = railY0 + railH;
        b.face(
          f.pt(u0 + 0.02, railY0, 0.02),
          f.n * (depth - 0.04),
          V3.up * railH,
          -f.u,
          glassRail,
          depthBias: 0.02,
        );
        b.fBox(f, u0 + 0.006, u0 + 0.036, railY1 - 0.024, railY1 + 0.008,
            0.0, depth - 0.01,
            side: railMetal, top: deckOak);
      }
      if (!louverRightSide) {
        final railY0 = vBase + slabH;
        final railY1 = railY0 + railH;
        b.face(
          f.pt(u1 - 0.02, railY0, 0.02),
          f.n * (depth - 0.04),
          V3.up * railH,
          f.u,
          glassRail,
          depthBias: 0.02,
        );
        b.fBox(f, u1 - 0.036, u1 - 0.006, railY1 - 0.024, railY1 + 0.008,
            0.0, depth - 0.01,
            side: railMetal, top: deckOak);
      }

      // Vertical teak/cedar wood-slat louver screens
      final lY0 = vBase + slabH;
      final lY1 = vTop - 0.02;
      void addFrontSlats(double su0, double su1) {
        final span = su1 - su0;
        final count = math.max(4, (span / 0.064).round());
        final step = span / count;
        for (var i = 0; i < count; i++) {
          final x0 = su0 + i * step + 0.009;
          b.fBox(f, x0, x0 + step * 0.56, lY0, lY1, depth - 0.048, depth,
              side: i.isEven ? teakWood : pergolaWood, top: teakDark);
        }
        b.fBox(f, su0, su1, lY1 - 0.035, lY1, depth - 0.052, depth,
            side: teakDark, top: teakWood);
      }

      if (louverLeftFront) addFrontSlats(u0, (u0 + u1) * 0.50);
      if (louverRightFront) addFrontSlats((u0 + u1) * 0.50, u1);

      void addSideSlats(double uPos) {
        const count = 6;
        final step = (depth - 0.04) / count;
        for (var i = 0; i < count; i++) {
          final d0 = 0.02 + i * step;
          b.fBox(f, uPos - 0.024, uPos + 0.024, lY0, lY1, d0, d0 + step * 0.56,
              side: i.isEven ? teakWood : pergolaWood, top: teakDark);
        }
        b.fBox(f, uPos - 0.028, uPos + 0.028, lY1 - 0.035, lY1, 0.0, depth,
            side: teakDark, top: teakWood);
      }

      if (louverLeftSide) addSideSlats(u0 + 0.025);
      if (louverRightSide) addSideSlats(u1 - 0.025);

      // Top cedar wood-slat pergola roof
      if (hasPergolaTop) {
        final py0 = vTop - 0.03;
        final py1 = vTop + 0.035;
        b.fBox(f, u0, u0 + 0.05, py0, py1, 0.0, depth + 0.03,
            side: teakDark, top: pergolaWood);
        b.fBox(f, u1 - 0.05, u1, py0, py1, 0.0, depth + 0.03,
            side: teakDark, top: pergolaWood);
        b.fBox(f, u0, u1, py0, py1, depth - 0.01, depth + 0.035,
            side: teakWood, top: pergolaWood);
        const int slats = 6;
        for (var i = 0; i < slats; i++) {
          final d0 = 0.04 + i * ((depth - 0.06) / slats);
          b.fBox(f, u0 + 0.04, u1 - 0.04, py0 + 0.01, py1, d0, d0 + 0.038,
              side: teakWood, top: pergolaWood);
        }
      }
    }

    // 5. FRONT-RIGHT (+Z) FACADE (built cleanly from wall strips + balcony bays)
    final frontRight = Facade(
      V3(-hx, plinthH, hz),
      const V3(1, 0, 0),
      const V3(0, 0, 1),
      hx * 2,
      stories * storyH,
    );
    // Solid stucco strips around the 2 balcony stacks & behind stairwell
    b.fWall(frontRight, 0.0, 0.06, 0.0, stories * storyH, stucco);
    b.fWall(frontRight, 1.14, 2.10, 0.0, stories * storyH, stucco);
    b.fWall(frontRight, 3.18, hx * 2, 0.0, stories * storyH, stucco);

    // Left stack (u: 0.06..1.14)
    addHostelBalcony(
      f: frontRight,
      u0: 0.06,
      u1: 1.14,
      floor: 0,
      louverLeftFront: false,
      louverRightFront: false,
      louverLeftSide: false,
      louverRightSide: false,
      hasPergolaTop: false,
    );
    addHostelBalcony(
      f: frontRight,
      u0: 0.06,
      u1: 1.14,
      floor: 1,
      louverLeftFront: true,
      louverRightFront: false,
      louverLeftSide: false,
      louverRightSide: true,
      hasPergolaTop: false,
    );
    addHostelBalcony(
      f: frontRight,
      u0: 0.06,
      u1: 1.14,
      floor: 2,
      louverLeftFront: true,
      louverRightFront: false,
      louverLeftSide: false,
      louverRightSide: true,
      hasPergolaTop: false,
    );
    addHostelBalcony(
      f: frontRight,
      u0: 0.06,
      u1: 1.14,
      floor: 3,
      louverLeftFront: false,
      louverRightFront: false,
      louverLeftSide: false,
      louverRightSide: true,
      hasPergolaTop: true,
    );

    // Right stack (u: 2.10..3.18)
    addHostelBalcony(
      f: frontRight,
      u0: 2.10,
      u1: 3.18,
      floor: 0,
      louverLeftFront: false,
      louverRightFront: false,
      louverLeftSide: false,
      louverRightSide: false,
      hasPergolaTop: false,
    );
    addHostelBalcony(
      f: frontRight,
      u0: 2.10,
      u1: 3.18,
      floor: 1,
      louverLeftFront: true,
      louverRightFront: false,
      louverLeftSide: true,
      louverRightSide: true,
      hasPergolaTop: false,
    );
    addHostelBalcony(
      f: frontRight,
      u0: 2.10,
      u1: 3.18,
      floor: 2,
      louverLeftFront: true,
      louverRightFront: false,
      louverLeftSide: true,
      louverRightSide: false,
      hasPergolaTop: false,
    );
    addHostelBalcony(
      f: frontRight,
      u0: 2.10,
      u1: 3.18,
      floor: 3,
      louverLeftFront: false,
      louverRightFront: false,
      louverLeftSide: true,
      louverRightSide: false,
      hasPergolaTop: true,
    );

    // 6. FRONT-LEFT (-X) FACADE: Rear corner balcony stack + 4 paired windows!
    final frontLeft = Facade(
      V3(-hx, plinthH, -hz),
      const V3(0, 0, 1),
      const V3(-1, 0, 0),
      hz * 2,
      stories * storyH,
    );
    b.fWall(frontLeft, 0.0, 0.06, 0.0, stories * storyH, stucco);
    b.fWall(frontLeft, 1.10, 1.44, 0.0, stories * storyH, stucco);
    b.fWall(frontLeft, 2.34, hz * 2, 0.0, stories * storyH, stucco);
    // Column of 4 paired dark-framed casement windows (zero clipping!)
    for (var f = 0; f < stories; f++) {
      _wallWithPairedWindow(
        b,
        frontLeft,
        panelU0: 1.44,
        panelU1: 2.34,
        panelV0: f * storyH,
        panelV1: (f + 1) * storyH,
        winU0: 1.56,
        winU1: 2.22,
        winV0: f * storyH + 0.16,
        winV1: (f + 1) * storyH - 0.14,
        wallMat: stucco,
        frameMat: frameDark,
        glassMat: windowGlow,
        sillMat: sillDark,
      );
    }
    // Ground floor left door + 2 pale stone steps on rear half
    _wallWithPairedWindow(
      b,
      frontLeft,
      panelU0: 0.06,
      panelU1: 1.10,
      panelV0: 0.0,
      panelV1: storyH,
      winU0: 0.28,
      winU1: 0.96,
      winV0: 0.04,
      winV1: storyH - 0.12,
      wallMat: stucco,
      frameMat: frameDark,
      glassMat: windowGlow,
    );
    b.fBox(frontLeft, 0.22, 1.04, 0.0, 0.09, 0.0, 0.20,
        side: stepStone, top: slabWhite);
    b.fBox(frontLeft, 0.22, 1.04, 0.0, 0.045, 0.20, 0.34,
        side: stepStone, top: slabWhite);
    // Upper 3 cantilevered balconies on rear half
    addHostelBalcony(
      f: frontLeft,
      u0: 0.06,
      u1: 1.10,
      floor: 1,
      louverLeftFront: true,
      louverRightFront: true,
      louverLeftSide: true,
      louverRightSide: true,
      hasPergolaTop: false,
    );
    addHostelBalcony(
      f: frontLeft,
      u0: 0.06,
      u1: 1.10,
      floor: 2,
      louverLeftFront: false,
      louverRightFront: false,
      louverLeftSide: false,
      louverRightSide: false,
      hasPergolaTop: false,
    );
    addHostelBalcony(
      f: frontLeft,
      u0: 0.06,
      u1: 1.10,
      floor: 3,
      louverLeftFront: true,
      louverRightFront: false,
      louverLeftSide: true,
      louverRightSide: true,
      hasPergolaTop: true,
    );

    // 7. BACK-RIGHT (+X) & BACK-LEFT (-Z) FACADES for full 360° fidelity
    final backRight = Facade(
      V3(hx, plinthH, hz),
      const V3(0, 0, -1),
      const V3(1, 0, 0),
      hz * 2,
      stories * storyH,
    );
    b.fWall(backRight, 0.0, 0.30, 0.0, stories * storyH, stucco);
    b.fWall(backRight, 1.20, 1.54, 0.0, stories * storyH, stucco);
    b.fWall(backRight, 2.58, hz * 2, 0.0, stories * storyH, stucco);
    for (var f = 0; f < stories; f++) {
      _wallWithPairedWindow(
        b,
        backRight,
        panelU0: 0.30,
        panelU1: 1.20,
        panelV0: f * storyH,
        panelV1: (f + 1) * storyH,
        winU0: 0.42,
        winU1: 1.08,
        winV0: f * storyH + 0.16,
        winV1: (f + 1) * storyH - 0.14,
        wallMat: stucco,
        frameMat: frameDark,
        glassMat: windowGlow,
        sillMat: sillDark,
      );
    }
    _wallWithPairedWindow(
      b,
      backRight,
      panelU0: 1.54,
      panelU1: 2.58,
      panelV0: 0.0,
      panelV1: storyH,
      winU0: 1.66,
      winU1: 2.34,
      winV0: 0.04,
      winV1: storyH - 0.12,
      wallMat: stucco,
      frameMat: frameDark,
      glassMat: windowGlow,
    );
    addHostelBalcony(
      f: backRight,
      u0: 1.54,
      u1: 2.58,
      floor: 1,
      louverLeftFront: false,
      louverRightFront: true,
      louverLeftSide: false,
      louverRightSide: true,
      hasPergolaTop: false,
    );
    addHostelBalcony(
      f: backRight,
      u0: 1.54,
      u1: 2.58,
      floor: 2,
      louverLeftFront: true,
      louverRightFront: false,
      louverLeftSide: true,
      louverRightSide: false,
      hasPergolaTop: false,
    );
    addHostelBalcony(
      f: backRight,
      u0: 1.54,
      u1: 2.58,
      floor: 3,
      louverLeftFront: false,
      louverRightFront: false,
      louverLeftSide: true,
      louverRightSide: true,
      hasPergolaTop: true,
    );

    final backLeft = Facade(
      V3(hx, plinthH, -hz),
      const V3(-1, 0, 0),
      const V3(0, 0, -1),
      hx * 2,
      stories * storyH,
    );
    final bayEdges = [0.0, 1.08, 2.16, hx * 2];
    for (var f = 0; f < stories; f++) {
      for (var col = 0; col < 3; col++) {
        final pu0 = bayEdges[col];
        final pu1 = bayEdges[col + 1];
        _wallWithPairedWindow(
          b,
          backLeft,
          panelU0: pu0,
          panelU1: pu1,
          panelV0: f * storyH,
          panelV1: (f + 1) * storyH,
          winU0: pu0 + 0.18,
          winU1: pu1 - 0.18,
          winV0: f * storyH + 0.16,
          winV1: (f + 1) * storyH - 0.14,
          wallMat: stucco,
          frameMat: frameDark,
          glassMat: windowGlow,
          sillMat: sillDark,
        );
      }
    }

    // 8. Potted white-ceramic terrace plants + ground stone-edge bushes!
    b.pottedPlant(
      V3(-hx + 0.24, plinthH + 0.09, hz + 0.22),
      potRadius: 0.095,
      potHeight: 0.14,
      potColor: const Color(0xFFF5F3EE),
      seed: 11,
    );
    b.pottedPlant(
      V3(-hx + 0.96, plinthH + 0.09, hz + 0.22),
      potRadius: 0.09,
      potHeight: 0.13,
      potColor: const Color(0xFFF5F3EE),
      seed: 19,
    );
    b.pottedPlant(
      V3(hx - 0.26, plinthH + 0.09, hz + 0.24),
      potRadius: 0.095,
      potHeight: 0.14,
      potColor: const Color(0xFFF5F3EE),
      seed: 27,
    );

    const hostelGreens = [
      Color(0xFF4F6137),
      Color(0xFF5E7142),
      Color(0xFF3E4E2B),
      Color(0xFF6B7F4D),
    ];
    b.bush(V3(-hx - 0.22, plinthH, -hz + 0.04), 0.14, 1, palette: hostelGreens);
    b.bush(V3(-hx - 0.20, plinthH, -0.02), 0.13, 2, palette: hostelGreens);
    b.bush(V3(-0.98, plinthH, hz + 0.30), 0.12, 3, palette: hostelGreens);
    b.bush(V3(-0.62, plinthH, hz + 0.30), 0.11, 4, palette: hostelGreens);
    b.bush(V3(0.70, plinthH, hz + 0.30), 0.12, 5, palette: hostelGreens);
    b.bush(V3(1.06, plinthH, hz + 0.30), 0.11, 6, palette: hostelGreens);

    return b.build(
      'hostel',
      radius: 2.75,
      height: stTop + 0.15,
      homeYaw: 0.785,
      groundY: 0.0,
      pitch: 0.54,
    );
  }

  // ===========================================================================
  // 2. HOTEL — Tall slender luxury travertine & dark-bronze vertical-fin tower,
  //    double-height glowing amber lobby, bronze-trimmed entrance marquee with
  //    ivory top panel, and stepped rooftop mechanical penthouse.
  // ===========================================================================
  static Model3D _buildHotel() {
    final b = MeshBuilder(maxCell: 0.34);

    // Exact studio-matched palette from hotel_3d.jpg
    const travertine = Mat(Color(0xFFEAE5DC));
    const travertineTop = Mat(Color(0xFFF2EEE6));
    const travertineFin = Mat(Color(0xFFE7E2D7));
    const bronzeFin = Mat(Color(0xFF5D5043));
    const bronzeDark = Mat(Color(0xFF443930));
    const bronzeTrim = Mat(Color(0xFF766453));
    const glassCore = Mat(Color(0xFF36302A));
    const spandrelDark = Mat(Color(0xFF28231E));
    const lobbyGlowBright = Mat(Color(0xFFF6C987), unlit: true);
    const lobbyGlowWarm = Mat(Color(0xFFE8A860), unlit: true);
    const lobbyGlowDeep = Mat(Color(0xFFCE843E), unlit: true);
    const canopyInset = Mat(Color(0xFFF1EDE6));

    const double hx = 0.96; // footprint = 1.92 x 1.92
    const double hz = 0.96;
    const double towerH = 4.95;
    const double lobbyH = 1.24;
    const double pierW = 0.24;

    // 1. Recessed dark glazed tower core (strictly inset behind piers & fins
    //    with zero overlap so fins NEVER clip with core cells!)
    const double cx = hx - 0.17;
    const double cz = hz - 0.17;
    b.shadows.add([
      V3(-hx, 0, -hz),
      V3(hx, 0, -hz),
      V3(hx, 0, hz),
      V3(-hx, 0, hz),
      V3(-hx, towerH, -hz),
      V3(hx, towerH, -hz),
      V3(hx, towerH, hz),
      V3(-hx, towerH, hz),
    ]);
    // Flat recessed roof deck
    b.face(V3(-hx + pierW, towerH - 0.08, -hz + pierW),
        V3((hx - pierW) * 2, 0, 0), V3(0, 0, (hz - pierW) * 2),
        V3.up, travertineTop,
        cell: 0.45);

    // Core dark glass walls built floor-by-floor with spandrel bands as `kids`
    const int floors = 9;
    final double upperStart = lobbyH;
    final double floorStep = (towerH - 0.08 - upperStart) / floors;
    final coreFaces = [
      Facade(V3(-cx, 0, -cz), const V3(0, 0, 1), const V3(-1, 0, 0), cz * 2,
          towerH),
      Facade(V3(-cx, 0, cz), const V3(1, 0, 0), const V3(0, 0, 1), cx * 2,
          towerH),
      Facade(V3(cx, 0, cz), const V3(0, 0, -1), const V3(1, 0, 0), cz * 2,
          towerH),
      Facade(V3(cx, 0, -cz), const V3(-1, 0, 0), const V3(0, 0, -1), cx * 2,
          towerH),
    ];

    for (var fi = 0; fi < coreFaces.length; fi++) {
      final cf = coreFaces[fi];
      // Upper 9 stories of recessed dark hotel glazing
      for (var f = 0; f < floors; f++) {
        final y0 = upperStart + f * floorStep;
        final y1 = y0 + floorStep;
        // Split horizontally into 4 neat cells so depth sorting with fins is ultra-local
        for (var seg = 0; seg < 4; seg++) {
          final su0 = cf.w * (seg / 4.0);
          final su1 = cf.w * ((seg + 1) / 4.0);
          final cell = b.fCell(cf, su0, su1, y0, y1, glassCore);
          b.fKid(cell, cf, su0, su1, y0, y0 + 0.09, spandrelDark, d: 0.004);
        }
      }
      // Double-height glowing warm amber lobby glass on ground zone (0..lobbyH)
      final isHeroLobby = fi == 0 || fi == 1;
      for (var seg = 0; seg < 4; seg++) {
        final su0 = cf.w * (seg / 4.0);
        final su1 = cf.w * ((seg + 1) / 4.0);
        final cell = b.fCell(
          cf,
          su0,
          su1,
          0.0,
          lobbyH,
          isHeroLobby ? lobbyGlowWarm : lobbyGlowDeep,
        );
        if (isHeroLobby) {
          b.fKid(cell, cf, su0, su1, 0.72, lobbyH - 0.02, lobbyGlowBright,
              d: 0.004);
          b.fKid(cell, cf, su0, su1, 0.0, 0.22, lobbyGlowDeep, d: 0.004);
          // Horizontal bronze lobby transom mullions
          b.fKid(cell, cf, su0, su1, 0.68, 0.72, bronzeDark, d: 0.008);
          b.fKid(cell, cf, su0, su1, 0.94, 0.97, bronzeDark, d: 0.008);
        }
        // Vertical bronze mullion between segments
        if (seg > 0) {
          b.fKid(cell, cf, su0, su0 + 0.025, 0.0, lobbyH, bronzeDark, d: 0.008);
        }
      }
    }

    // 2. Four tall solid pale-travertine corner piers (subdivided cleanly to
    //    match vertical fin cells)
    final corners = [
      (-hx, -hx + pierW, -hz, -hz + pierW),
      (-hx, -hx + pierW, hz - pierW, hz),
      (hx - pierW, hx, hz - pierW, hz),
      (hx - pierW, hx, -hz, -hz + pierW),
    ];
    for (final c in corners) {
      b.box(
        c.$1,
        c.$2,
        0.0,
        towerH,
        c.$3,
        c.$4,
        side: travertine,
        top: travertineTop,
        cell: 0.34,
      );
    }

    // Roof perimeter parapet rims linking corner piers
    b.box(-hx + pierW, hx - pierW, towerH - 0.16, towerH - 0.02, -hz,
        -hz + 0.16,
        side: travertine, top: travertineTop, cell: 0.34);
    b.box(-hx + pierW, hx - pierW, towerH - 0.16, towerH - 0.02, hz - 0.16, hz,
        side: travertine, top: travertineTop, cell: 0.34);
    b.box(-hx, -hx + 0.16, towerH - 0.16, towerH - 0.02, -hz + pierW,
        hz - pierW,
        side: travertine, top: travertineTop, cell: 0.34);
    b.box(hx - 0.16, hx, towerH - 0.16, towerH - 0.02, -hz + pierW, hz - pierW,
        side: travertine, top: travertineTop, cell: 0.34);

    // 3. Stepped Rooftop Mechanical Penthouse (matching hotel_3d.jpg crown!)
    const double phY0 = towerH - 0.08;
    const double phY1 = towerH + 0.44;
    b.box(
      -0.64,
      0.56,
      phY0,
      phY1,
      -0.64,
      0.56,
      side: travertine,
      top: travertineTop,
      shadow: true,
      cell: 0.38,
    );
    b.box(-0.64, 0.56, phY1, phY1 + 0.08, -0.64, -0.55,
        side: travertine, top: travertineTop);
    b.box(-0.64, 0.56, phY1, phY1 + 0.08, 0.47, 0.56,
        side: travertine, top: travertineTop);
    b.box(-0.64, -0.55, phY1, phY1 + 0.08, -0.55, 0.47,
        side: travertine, top: travertineTop);
    b.box(0.47, 0.56, phY1, phY1 + 0.08, -0.55, 0.47,
        side: travertine, top: travertineTop);

    // Helper: dense razor-sharp alternating pale-travertine & dark-bronze vertical
    // fins strictly in front of the recessed glass core (d0 = 0.01 .. d1 = 0.17)!
    void addFacadeFins({
      required Facade f,
      required double vStart,
      required double vEnd,
    }) {
      const int finCount = 11;
      final double uStart = 0.08;
      final double uEnd = f.w - 0.08;
      final double step = (uEnd - uStart) / (finCount - 1);
      for (var i = 0; i < finCount; i++) {
        final uc = uStart + i * step;
        final isBronze = i.isOdd;
        final fw = isBronze ? 0.048 : 0.058;
        final fd = isBronze ? 0.135 : 0.165;
        b.fBox(
          f,
          uc - fw * 0.5,
          uc + fw * 0.5,
          vStart,
          vEnd,
          0.01,
          fd,
          side: bronzeFin,
          top: isBronze ? bronzeDark : travertineTop,
          front: isBronze ? bronzeDark : travertineFin,
          shared: false,
          cell: 0.34,
        );
      }
    }

    // 4. FRONT-LEFT (-X) FACADE: Entrance Portal + Bronze/Ivory Canopy + Fins!
    final frontLeftCore = coreFaces[0]; // at x = -cx, u = 0..2*cz
    // Vertical fins starting cleanly above entrance portal lintel
    addFacadeFins(
      f: frontLeftCore,
      vStart: lobbyH + 0.16,
      vEnd: towerH + 0.02,
    );

    // Travertine portal lintel & bronze inner surround framing the glowing lobby
    b.fBox(frontLeftCore, -0.02, frontLeftCore.w + 0.02, lobbyH, lobbyH + 0.16,
        0.0, 0.17,
        side: travertine, top: travertineTop, shared: false, cell: 0.32);
    b.fBox(frontLeftCore, 0.0, 0.075, 0.0, lobbyH, 0.0, 0.13,
        side: bronzeTrim, top: bronzeDark, shared: false, cell: 0.32);
    b.fBox(frontLeftCore, frontLeftCore.w - 0.075, frontLeftCore.w, 0.0, lobbyH,
        0.0, 0.13,
        side: bronzeTrim, top: bronzeDark, shared: false, cell: 0.32);
    b.fBox(frontLeftCore, 0.075, frontLeftCore.w - 0.075, lobbyH - 0.07, lobbyH,
        0.0, 0.13,
        side: bronzeTrim, top: bronzeDark, shared: false, cell: 0.32);

    // Projecting bronze-trimmed flat entrance marquee canopy + clean ivory top inset!
    final canopyU0 = 0.04;
    final canopyU1 = frontLeftCore.w - 0.04;
    // Outer bronze marquee slab (sides + front + single unsplit top hosting ivory inset as kid!)
    final cO = frontLeftCore.pt(canopyU0, 0.66, 0.04);
    final cW = canopyU1 - canopyU0;
    const cH = 0.11;
    const cD = 0.64;
    final ex = frontLeftCore.u * cW;
    final ey = V3.up * cH;
    final ez = frontLeftCore.n * cD;
    // Left, right, front bronze fascia faces
    b.face(cO + ex, ey, ez, frontLeftCore.u, bronzeTrim, cell: 0.32);
    b.face(cO, ez, ey, -frontLeftCore.u, bronzeTrim, cell: 0.32);
    b.face(cO + ez, ex, ey, frontLeftCore.n, bronzeDark, cell: 0.32);
    b.shadows.add([
      cO,
      cO + ex,
      cO + ez,
      cO + ex + ez,
      cO + ey,
      cO + ex + ey,
      cO + ez + ey,
      cO + ex + ey + ez,
    ]);
    // Single top face of bronze canopy with crisp off-white ivory inset attached as `kid` (ZERO grid lines!)
    final canopyTopHost = b.poly(
      [cO + ey, cO + ey + ex, cO + ey + ex + ez, cO + ey + ez],
      V3.up,
      bronzeFin,
      sortPt: cO + ey + ex * 0.5 + ez * 0.5,
      depthBias: 0.02,
    );
    const padU = 0.09;
    const padD = 0.09;
    final iO = cO + ey + frontLeftCore.u * padU + frontLeftCore.n * padD + V3.up * 0.006;
    final iEx = frontLeftCore.u * (cW - padU * 2);
    final iEz = frontLeftCore.n * (cD - padD * 2);
    canopyTopHost.kids.add(
      Poly(
        [iO, iO + iEx, iO + iEx + iEz, iO + iEz],
        V3.up,
        canopyInset,
        canopyTopHost.sortPt,
      ),
    );

    // 5. FRONT-RIGHT (+Z), BACK-RIGHT (+X), BACK-LEFT (-Z): Full-height dense fins!
    addFacadeFins(f: coreFaces[1], vStart: 0.0, vEnd: towerH + 0.02);
    addFacadeFins(f: coreFaces[2], vStart: 0.0, vEnd: towerH + 0.02);
    addFacadeFins(f: coreFaces[3], vStart: 0.0, vEnd: towerH + 0.02);

    return b.build(
      'hotel',
      radius: 1.78,
      height: phY1 + 0.14,
      homeYaw: 0.785,
      groundY: 0.0,
      pitch: 0.53,
    );
  }

  // ===========================================================================
  // 3. PG / CO-LIVING — 7-story notched contemporary apartment block with crisp
  //    white corner piers, recessed warm sand-beige middle bays, glass-railed
  //    balconies with tiny potted greenery, upper green terrace step-backs,
  //    and a lush walled rooftop garden with trees & concrete planters.
  // ===========================================================================
  static Model3D _buildPg() {
    final b = MeshBuilder(maxCell: 0.42);

    // Exact studio-matched palette from pg_3d.jpg
    const whiteStucco = Mat(Color(0xFFF6F5F2));
    const whiteTop = Mat(Color(0xFFFCFBFA));
    const sandStone = Mat(Color(0xFFDDD0BC));
    const sandRecess = Mat(Color(0xFFD1C2AC));
    const roofDeck = Mat(Color(0xFFE5E1D9));
    const planterConcrete = Mat(Color(0xFFCECAC0));
    const soilDark = Mat(Color(0xFF6B5C4B));
    const frameDark = Mat(Color(0xFF42403C));
    const winGlass = Mat(Color(0xFF7A756D));
    const winWarm = Mat(Color(0xFFB9A48B));
    const glassRail = Mat(
      Color(0x529FB1B9),
      doubleSided: true,
      edge: 0.24,
      edgeDarken: 0.65,
    );
    const railTop = Mat(Color(0xFFA2A8AC));

    const double half = 1.58; // 3.16 x 3.16 overall footprint
    const int floors = 7;
    const double floorH = 0.56;
    final double roofY = floors * floorH; // 3.92
    final double parapetY = roofY + 0.24; // 4.16
    const double cornerSpan = 0.94;
    const double recessD = 0.24;
    final double core = half - recessD; // 1.34

    // 1. Building shadow hull + flat rooftop garden deck
    b.shadows.add([
      V3(-half, 0, -half),
      V3(half, 0, -half),
      V3(half, 0, half),
      V3(-half, 0, half),
      V3(-half, parapetY, -half),
      V3(half, parapetY, -half),
      V3(half, parapetY, half),
      V3(-half, parapetY, half),
    ]);
    b.face(V3(-core, roofY, -core), V3(core * 2, 0, 0), V3(0, 0, core * 2),
        V3.up, roofDeck,
        cell: 0.48);

    // 2. Four Crisp-White Protruding Corner Balcony Piers (stacked 7-story
    //    open-corner frames with recessed loggias, glass railings & potted plants!)
    void addCornerWing(int sx, int sz, int seedBase) {
      final xOut = sx * half;
      final zOut = sz * half;
      final xIn = sx * (half - cornerSpan);
      final zIn = sz * (half - cornerSpan);
      final xMin = math.min(xOut, xIn);
      final xMax = math.max(xOut, xIn);
      final zMin = math.min(zOut, zIn);
      final zMax = math.max(zOut, zIn);

      // Recessed warm sand interior room box strictly behind balcony depth (0.36 inset)
      const double balcD = 0.36;
      final rInX0 = sx < 0 ? xMin + balcD : xMin;
      final rInX1 = sx < 0 ? xMax : xMax - balcD;
      final rInZ0 = sz < 0 ? zMin + balcD : zMin;
      final rInZ1 = sz < 0 ? zMax : zMax - balcD;

      // Top of corner interior roof
      b.face(
        V3(rInX0, roofY, rInZ0),
        V3(rInX1 - rInX0, 0, 0),
        V3(0, 0, rInZ1 - rInZ0),
        V3.up,
        roofDeck,
      );
      // Recessed warm sand interior faces with glazed balcony doors as `kids`!
      final innerXWall = Facade(
        V3(sx < 0 ? rInX0 : rInX1, 0.0, sx < 0 ? rInZ0 : rInZ1),
        V3(0, 0, sx < 0 ? 1 : -1),
        V3(sx.toDouble(), 0, 0),
        rInZ1 - rInZ0,
        roofY,
      );
      final innerZWall = Facade(
        V3(sz < 0 ? rInX1 : rInX0, 0.0, sz < 0 ? rInZ0 : rInZ1),
        V3(sz < 0 ? -1 : 1, 0, 0),
        V3(0, 0, sz.toDouble()),
        rInX1 - rInX0,
        roofY,
      );
      for (var f = 0; f < floors; f++) {
        final y0 = f * floorH;
        final y1 = (f + 1) * floorH;
        _wallWithPairedWindow(
          b,
          innerXWall,
          panelU0: 0.0,
          panelU1: innerXWall.w,
          panelV0: y0,
          panelV1: y1,
          winU0: 0.08,
          winU1: innerXWall.w - 0.08,
          winV0: y0 + 0.08,
          winV1: y1 - 0.05,
          wallMat: sandRecess,
          frameMat: frameDark,
          glassMat: f.isOdd ? winWarm : winGlass,
        );
        _wallWithPairedWindow(
          b,
          innerZWall,
          panelU0: 0.0,
          panelU1: innerZWall.w,
          panelV0: y0,
          panelV1: y1,
          winU0: 0.08,
          winU1: innerZWall.w - 0.08,
          winV0: y0 + 0.08,
          winV1: y1 - 0.05,
          wallMat: sandRecess,
          frameMat: frameDark,
          glassMat: f.isEven ? winWarm : winGlass,
        );
      }

      // Outer slim white corner pillar running full height (0..parapetY)
      const double colW = 0.14;
      final cx0 = sx < 0 ? xOut : xOut - colW;
      final cx1 = sx < 0 ? xOut + colW : xOut;
      final cz0 = sz < 0 ? zOut : zOut - colW;
      final cz1 = sz < 0 ? zOut + colW : zOut;
      b.box(cx0, cx1, 0.0, parapetY, cz0, cz1,
          side: whiteStucco, top: whiteTop, cell: 0.42);

      // Two sturdy white flank piers connecting corner balcony frame to center bay
      const double flankW = 0.16;
      final fx0 = sx < 0 ? xMax - flankW : xMin;
      final fx1 = sx < 0 ? xMax : xMin + flankW;
      b.box(fx0, fx1, 0.0, parapetY, zMin, zMax,
          side: whiteStucco, top: whiteTop, cell: 0.42);
      final fz0 = sz < 0 ? zMax - flankW : zMin;
      final fz1 = sz < 0 ? zMax : zMin + flankW;
      b.box(xMin, xMax, 0.0, parapetY, fz0, fz1,
          side: whiteStucco, top: whiteTop, cell: 0.42);

      // Top white parapet beam wrapping the corner crown
      b.box(xMin, xMax, roofY, parapetY, cz0, cz1,
          side: whiteStucco, top: whiteTop, cell: 0.42);
      b.box(cx0, cx1, roofY, parapetY, zMin, zMax,
          side: whiteStucco, top: whiteTop, cell: 0.42);

      // Floor-by-floor white balcony slabs, glass railings & potted plants
      for (var f = 0; f < floors; f++) {
        final y0 = f * floorH;
        const slabT = 0.085;
        if (f == 6) continue; // Taller open top corner loggia matching pg_3d.jpg!

        // L-shaped balcony slab strictly in front of interior room
        b.box(xMin, xMax, y0, y0 + slabT, zMin, zMax,
            side: whiteStucco, top: roofDeck, cell: 0.48);

        final rY0 = y0 + slabT;
        const rH = 0.21;
        // Glass rail along Z-out opening
        final rx0 = sx < 0 ? xOut + colW : xMin + flankW;
        final rx1 = sx < 0 ? xMax - flankW : xOut - colW;
        final zRail = sz < 0 ? zOut + 0.04 : zOut - 0.04;
        b.face(
          V3(rx0, rY0, zRail),
          V3(rx1 - rx0, 0, 0),
          V3.up * rH,
          V3(0, 0, sz.toDouble()),
          glassRail,
          depthBias: 0.025,
        );
        b.box(rx0, rx1, rY0 + rH - 0.02, rY0 + rH, zRail - 0.015, zRail + 0.015,
            side: railTop, top: whiteTop);

        // Glass rail along X-out opening
        final rz0 = sz < 0 ? zOut + colW : zMin + flankW;
        final rz1 = sz < 0 ? zMax - flankW : zOut - colW;
        final xRail = sx < 0 ? xOut + 0.04 : xOut - 0.04;
        b.face(
          V3(xRail, rY0, rz0),
          V3(0, 0, rz1 - rz0),
          V3.up * rH,
          V3(sx.toDouble(), 0, 0),
          glassRail,
          depthBias: 0.025,
        );
        b.box(xRail - 0.015, xRail + 0.015, rY0 + rH - 0.02, rY0 + rH, rz0, rz1,
            side: railTop, top: whiteTop);

        // Tiny potted olive-green plants tucked inside alternating balconies!
        if ((f + seedBase) % 2 == 0) {
          final px = sx < 0 ? xOut + 0.23 : xOut - 0.23;
          final pz = sz < 0 ? zOut + 0.23 : zOut - 0.23;
          b.pottedPlant(
            V3(px, y0 + slabT, pz),
            potRadius: 0.058,
            potHeight: 0.08,
            potColor: const Color(0xFFE7E3DB),
            seed: seedBase * 17 + f * 5,
          );
        }
      }
    }

    addCornerWing(-1, 1, 1); // Hero front corner
    addCornerWing(-1, -1, 2); // Left corner
    addCornerWing(1, 1, 3); // Right corner
    addCornerWing(1, -1, 4); // Back corner

    // 3. Recessed Sand-Beige Middle Facade Bays — built per-story & per-column
    //    with windows attached as `kids` so ZERO window clipping ever occurs!
    final double midSpan = 2 * (half - cornerSpan); // 1.28
    void addMiddleBay({
      required Facade f,
      required int stepBackFloor,
      required int seed,
    }) {
      final halfU = f.w * 0.5;
      for (var fl = 0; fl < floors; fl++) {
        final v0 = fl * floorH;
        final v1 = (fl + 1) * floorH;
        final isRecessed = fl >= stepBackFloor;
        final wallD = isRecessed ? -0.22 : 0.0;
        final wallM = isRecessed ? sandRecess : sandStone;

        // Left window column panel
        _wallWithPairedWindow(
          b,
          f,
          panelU0: 0.0,
          panelU1: halfU,
          panelV0: v0,
          panelV1: v1,
          winU0: 0.11,
          winU1: halfU - 0.08,
          winV0: v0 + 0.10,
          winV1: v1 - 0.06,
          wallMat: wallM,
          frameMat: frameDark,
          glassMat: (fl + seed) % 3 == 0 ? winWarm : winGlass,
          d: wallD,
          horizontalTransom: true,
        );
        // Right window column panel
        _wallWithPairedWindow(
          b,
          f,
          panelU0: halfU,
          panelU1: f.w,
          panelV0: v0,
          panelV1: v1,
          winU0: halfU + 0.08,
          winU1: f.w - 0.11,
          winV0: v0 + 0.10,
          winV1: v1 - 0.06,
          wallMat: wallM,
          frameMat: frameDark,
          glassMat: (fl + seed) % 3 == 1 ? winWarm : winGlass,
          d: wallD,
          horizontalTransom: true,
        );
      }

      // Terrace step-back deck + glass railing + ornamental greenery!
      final terrY = stepBackFloor * floorH;
      // Terrace horizontal floor deck connecting outer bay edge to recessed wall
      b.face(
        f.pt(0.0, terrY, -0.22),
        f.u * f.w,
        f.n * 0.22,
        V3.up,
        roofDeck,
      );
      b.face(
        f.pt(0.02, terrY + 0.01, -0.02),
        f.u * (f.w - 0.04),
        V3.up * 0.22,
        f.n,
        glassRail,
        depthBias: 0.03,
      );
      b.fBox(f, 0.02, f.w - 0.02, terrY + 0.22, terrY + 0.245, -0.035, -0.005,
          side: railTop, top: whiteTop);
      const terrGreens = [
        Color(0xFF7B8E55),
        Color(0xFF667A44),
        Color(0xFF8C9F66),
      ];
      for (var g = 0; g < 4; g++) {
        final gu = 0.18 + g * ((f.w - 0.36) / 3);
        b.bush(f.pt(gu, terrY + 0.02, -0.12), 0.11, seed * 19 + g,
            palette: terrGreens, heightScale: 1.0);
      }
    }

    addMiddleBay(
      f: Facade(V3(-core, 0, -midSpan / 2), const V3(0, 0, 1),
          const V3(-1, 0, 0), midSpan, roofY),
      stepBackFloor: 5,
      seed: 1,
    );
    addMiddleBay(
      f: Facade(V3(-midSpan / 2, 0, core), const V3(1, 0, 0),
          const V3(0, 0, 1), midSpan, roofY),
      stepBackFloor: 6,
      seed: 2,
    );
    addMiddleBay(
      f: Facade(V3(core, 0, midSpan / 2), const V3(0, 0, -1),
          const V3(1, 0, 0), midSpan, roofY),
      stepBackFloor: 5,
      seed: 3,
    );
    addMiddleBay(
      f: Facade(V3(midSpan / 2, 0, -core), const V3(-1, 0, 0),
          const V3(0, 0, -1), midSpan, roofY),
      stepBackFloor: 6,
      seed: 4,
    );

    // 4. LUSH WALLED ROOFTOP GARDEN (signature crown of pg_3d.jpg!)
    b.box(-core, -core + 0.12, roofY, parapetY, -midSpan / 2, midSpan / 2,
        side: whiteStucco, top: whiteTop);
    b.box(core - 0.12, core, roofY, parapetY, -midSpan / 2, midSpan / 2,
        side: whiteStucco, top: whiteTop);
    b.box(-midSpan / 2, midSpan / 2, roofY, parapetY, core - 0.12, core,
        side: whiteStucco, top: whiteTop);
    b.box(-midSpan / 2, midSpan / 2, roofY, parapetY, -core, -core + 0.12,
        side: whiteStucco, top: whiteTop);

    // Central white rooftop stair bulkhead + dark door
    b.box(-0.34, 0.28, roofY, roofY + 0.44, -0.36, 0.24,
        side: whiteStucco, top: whiteTop, shadow: true);
    b.face(
      V3(0.286, roofY + 0.02, -0.18),
      const V3(0, 0, 0.22),
      const V3(0, 0.34, 0),
      const V3(1, 0, 0),
      frameDark,
    );

    // Rich geometric concrete rooftop planters + shrubs + 5 leafy rooftop trees
    const gardenGreens = [
      Color(0xFF6B8146),
      Color(0xFF566B37),
      Color(0xFF81975A),
      Color(0xFF475A2D),
    ];
    final planters = <List<double>>[
      [-1.16, -0.44, -1.16, -0.48],
      [0.42, 1.16, -1.16, -0.46],
      [-1.16, -0.46, 0.42, 1.16],
      [0.42, 1.16, 0.42, 1.16],
      [-0.36, 0.34, 0.48, 1.12],
      [-0.36, 0.34, -1.12, -0.50],
      [-1.12, -0.52, -0.34, 0.30],
      [0.50, 1.12, -0.32, 0.30],
    ];
    for (var i = 0; i < planters.length; i++) {
      final p = planters[i];
      b.box(p[0], p[1], roofY, roofY + 0.16, p[2], p[3],
          side: planterConcrete, top: soilDark);
      final cx = (p[0] + p[1]) * 0.5;
      final cz = (p[2] + p[3]) * 0.5;
      b.bush(V3(cx - 0.14, roofY + 0.14, cz - 0.10), 0.21, 100 + i * 3,
          palette: gardenGreens, heightScale: 0.92);
      b.bush(V3(cx + 0.14, roofY + 0.14, cz + 0.10), 0.19, 200 + i * 5,
          palette: gardenGreens, heightScale: 0.88);
    }

    b.miniTree(V3(0.84, roofY + 0.14, -0.82), 0.74, 0.31, 41,
        palette: gardenGreens, shadow: true);
    b.miniTree(V3(-0.82, roofY + 0.14, -0.82), 0.64, 0.27, 53,
        palette: gardenGreens, shadow: true);
    b.miniTree(V3(0.08, roofY + 0.14, 0.78), 0.66, 0.28, 67,
        palette: gardenGreens, shadow: true);
    b.miniTree(V3(-0.84, roofY + 0.14, 0.76), 0.58, 0.25, 79,
        palette: gardenGreens, shadow: true);
    b.miniTree(V3(0.80, roofY + 0.14, 0.78), 0.54, 0.23, 83,
        palette: gardenGreens, shadow: true);

    return b.build(
      'pg',
      radius: 2.38,
      height: roofY + 0.88,
      homeYaw: 0.785,
      groundY: 0.0,
      pitch: 0.55,
    );
  }

  // ===========================================================================
  // 4. TOURIST STAY — Circular concrete diorama disc with faceted beige-linen
  //    geodesic glamping dome (panoramic front timber-lattice glass windows
  //    revealing bed, rug & glowing lantern inside, arched entry porch) on the
  //    left, horizontal cedar wood-slat tiny cabin (short piers, glass door,
  //    2-step light pine porch, horizontal side window) on the right, lush
  //    shrubs & 2 terracotta ornamental-grass pots in front center!
  // ===========================================================================
  static Model3D _buildStay() {
    final b = MeshBuilder(maxCell: 0.36);

    // Exact studio-matched palette from stay_3d.jpg
    const discTop = Mat(Color(0xFFDCDEDF));
    const discSide = Mat(Color(0xFFC0C3C6));
    const domeCanvasLight = Mat(
      Color(0xFFDFD2C0),
      edge: 0.16,
      edgeDarken: 0.74,
      doubleSided: true,
    );
    const domeCanvasMid = Mat(
      Color(0xFFD6C7B2),
      edge: 0.16,
      edgeDarken: 0.74,
      doubleSided: true,
    );
    const domeCanvasWarm = Mat(
      Color(0xFFCCBBA4),
      edge: 0.16,
      edgeDarken: 0.74,
      doubleSided: true,
    );
    const domeGlass = Mat(
      Color(0x28C4D5E0),
      doubleSided: true,
    );
    const domeWood = Mat(Color(0xFFD2A879));
    const domeFloor = Mat(Color(0xFFD8AF7F));
    const bedCream = Mat(Color(0xFFF1E8D8));
    const bedThrow = Mat(Color(0xFFB78A63));
    const rugTaupe = Mat(Color(0xFFB69F85));
    const lanternGlow = Mat(Color(0xFFFFE08A), unlit: true);
    const lanternCap = Mat(Color(0xFF473C35));

    const cedarA = Mat(Color(0xFFC48551));
    const cedarB = Mat(Color(0xFFB97A47));
    const cedarDark = Mat(Color(0xFF9E6437));
    const cedarRoof = Mat(Color(0xFFCC8F5C));
    const pineTop = Mat(Color(0xFFE4C497));
    const pineSide = Mat(Color(0xFFCFA877));
    const frameCharcoal = Mat(Color(0xFF3E3B39));
    const cabinGlass = Mat(Color(0xFF9AA2A7));
    const cabinDoorGlass = Mat(Color(0xFF6B635C));

    const double discR = 2.62;
    const double discH = 0.15;

    // 1. Smooth Circular Concrete Diorama Disc (ground: true, baseShadow: true)
    b.prism(
      V3.zero,
      discR,
      discH,
      36,
      discSide,
      top: discTop,
      ground: true,
      baseShadow: true,
    );

    // -------------------------------------------------------------------------
    // 2. LEFT SIDE: FACETED BEIGE-LINEN GEODESIC GLAMPING DOME
    //    At homeYaw +0.785: cam.x = 0.707*(x+z), cam.z = 0.707*(-x+z).
    //    Placing dome at (-0.82, discH, -0.68) puts it cleanly on the LEFT
    //    (cam.x = -1.06, cam.z = +0.10), side-by-side with the cabin on the RIGHT!
    // -------------------------------------------------------------------------
    const domeC = V3(-0.82, discH, -0.68);
    const double domeR = 0.98;
    const double baseRingH = 0.10;
    const double domeBaseY = discH + baseRingH;

    // 12-sided warm wooden plinth base ring + interior wooden deck floor
    b.prism(
      domeC,
      domeR + 0.04,
      baseRingH,
      12,
      domeWood,
      top: domeFloor,
      shadow: true,
    );

    // Cozy visible interior (area rug, wooden bed with cream pillows & caramel
    // throw blanket, and bright glowing warm camping lantern inside doorway!)
    // Oriented so viewer looking from camera direction (-0.707, 0, +0.707) sees
    // the full bed through the front-left triangular glass & lantern inside arch!
    b.box(
      domeC.x - 0.32,
      domeC.x + 0.32,
      domeBaseY,
      domeBaseY + 0.022,
      domeC.z - 0.12,
      domeC.z + 0.46,
      side: rugTaupe,
      top: rugTaupe,
    );
    b.box(
      domeC.x - 0.46,
      domeC.x + 0.24,
      domeBaseY,
      domeBaseY + 0.16,
      domeC.z - 0.46,
      domeC.z + 0.12,
      side: domeWood,
      top: domeWood,
    );
    b.box(
      domeC.x - 0.43,
      domeC.x + 0.21,
      domeBaseY + 0.16,
      domeBaseY + 0.31,
      domeC.z - 0.43,
      domeC.z + 0.09,
      side: bedCream,
      top: bedCream,
    );
    // Warm caramel throw blanket folded across the foot of the bed
    b.box(
      domeC.x - 0.44,
      domeC.x - 0.02,
      domeBaseY + 0.23,
      domeBaseY + 0.33,
      domeC.z - 0.44,
      domeC.z + 0.10,
      side: bedThrow,
      top: bedThrow,
    );
    // Two plump cream pillows at head of bed
    b.box(
      domeC.x + 0.02,
      domeC.x + 0.19,
      domeBaseY + 0.31,
      domeBaseY + 0.41,
      domeC.z - 0.38,
      domeC.z - 0.14,
      side: bedCream,
      top: bedCream,
    );
    b.box(
      domeC.x + 0.02,
      domeC.x + 0.19,
      domeBaseY + 0.31,
      domeBaseY + 0.41,
      domeC.z - 0.08,
      domeC.z + 0.07,
      side: bedCream,
      top: bedCream,
    );
    // Warm glowing vintage camping lantern sitting right inside the open arch!
    final lanternPos = V3(domeC.x + 0.06, domeBaseY + 0.02, domeC.z + 0.42);
    b.prism(lanternPos, 0.056, 0.032, 8, lanternCap);
    b.prism(V3(lanternPos.x, lanternPos.y + 0.032, lanternPos.z), 0.052, 0.13,
        8, lanternGlow);
    b.prism(V3(lanternPos.x, lanternPos.y + 0.162, lanternPos.z), 0.060, 0.032,
        8, lanternCap);

    // Authentic triangulated Geodesic Dome Hemisphere (3 rings + zenith apex)
    // At homeYaw +0.785: viewer is at azimuth +2.356 rad (-X, +Z).
    // Arch doorway points front-right (+1.72 rad) & panoramic triangular glass
    // faces front-left/viewer (+2.52 rad) — exact match to stay_3d.jpg!
    const double archAngle = 1.72;
    const double glassCenterAngle = 2.42;
    final rings = <List<V3>>[];
    const int ringSegs = 12;
    final elevs = [0.0, 0.48, 0.96, 1.34];
    const double yScale = 0.98;
    for (var r = 0; r < elevs.length; r++) {
      final el = elevs[r];
      final rr = domeR * math.cos(el);
      final yy = domeBaseY + domeR * math.sin(el) * yScale;
      final phase = r.isOdd ? (math.pi / ringSegs) : 0.0;
      final pts = <V3>[];
      for (var i = 0; i < ringSegs; i++) {
        final a = phase + i * (2 * math.pi / ringSegs);
        pts.add(V3(domeC.x + math.cos(a) * rr, yy, domeC.z + math.sin(a) * rr));
      }
      rings.add(pts);
    }
    final apex = V3(domeC.x, domeBaseY + domeR * yScale, domeC.z);
    b.shadows.add([...rings[0], ...rings[1], ...rings[2], apex]);

    double angleDiff(double a, double bAng) {
      var d = (a - bAng) % (2 * math.pi);
      if (d > math.pi) d -= 2 * math.pi;
      if (d < -math.pi) d += 2 * math.pi;
      return d.abs();
    }

    final canvasMats = [domeCanvasLight, domeCanvasMid, domeCanvasWarm];

    void addDomeTri(V3 p0, V3 p1, V3 p2, int band, int idx) {
      final cen = MeshBuilder.centroidOf([p0, p1, p2]);
      final rel = cen - V3(domeC.x, domeBaseY, domeC.z);
      final az = math.atan2(rel.z, rel.x);
      final diffArch = angleDiff(az, archAngle);
      final diffGlass = angleDiff(az, glassCenterAngle);

      // Cutout for arched entrance doorway
      if (band == 0 && diffArch < 0.34) return;

      // Panoramic triangular timber-lattice glass windows facing viewer on front-left
      // plus right flank of doorway (revealing cozy bed, rug & lantern inside!)
      final isGlassWindow =
          (band == 0 && (diffGlass < 0.96 || diffArch < 0.85)) ||
              (band == 1 && diffGlass < 0.52);
      final outHint = rel.normalized();

      if (isGlassWindow) {
        b.orientedPoly([p0, p1, p2], outHint, domeGlass, depthBias: 0.014);
        b.beam(p0, p1, 0.032, domeWood, depthBias: 0.024);
        b.beam(p1, p2, 0.032, domeWood, depthBias: 0.024);
        b.beam(p2, p0, 0.032, domeWood, depthBias: 0.024);
      } else {
        final mat = canvasMats[(idx + band * 2) % canvasMats.length];
        b.orientedPoly([p0, p1, p2], outHint, mat);
      }
    }

    for (var band = 0; band < rings.length - 1; band++) {
      final lo = rings[band];
      final hi = rings[band + 1];
      for (var i = 0; i < ringSegs; i++) {
        final j = (i + 1) % ringSegs;
        if (band.isEven) {
          addDomeTri(lo[i], lo[j], hi[i], band, i * 2);
          addDomeTri(lo[j], hi[j], hi[i], band, i * 2 + 1);
        } else {
          addDomeTri(lo[i], lo[j], hi[j], band, i * 2);
          addDomeTri(lo[i], hi[j], hi[i], band, i * 2 + 1);
        }
      }
    }
    final topRing = rings.last;
    for (var i = 0; i < ringSegs; i++) {
      final j = (i + 1) % ringSegs;
      addDomeTri(topRing[i], topRing[j], apex, 3, i);
    }

    // Arched Canvas & Wood Entrance Porch Tunnel projecting front-right!
    final dDir = V3(math.cos(archAngle), 0, math.sin(archAngle));
    final dRight = V3(-dDir.z, 0, dDir.x);
    final porchOrigin = V3(domeC.x, domeBaseY, domeC.z) + dDir * (domeR * 0.78);
    const double archHalfW = 0.28;
    const double archWallH = 0.28;
    const double archR = 0.28;
    const double porchLen = 0.28;
    const int archSteps = 8;

    List<V3> archProfile(double along, double radiusScale) {
      final base = porchOrigin + dDir * along;
      final hw = archHalfW * radiusScale;
      final r = archR * radiusScale;
      final pts = <V3>[
        base - dRight * hw,
        base - dRight * hw + V3.up * archWallH,
      ];
      for (var s = 1; s < archSteps; s++) {
        final t = math.pi * (1.0 - s / archSteps);
        pts.add(
          base +
              dRight * (math.cos(t) * r) +
              V3.up * (archWallH + math.sin(t) * r),
        );
      }
      pts
        ..add(base + dRight * hw + V3.up * archWallH)
        ..add(base + dRight * hw);
      return pts;
    }

    final backArch = archProfile(0.0, 1.0);
    final frontArch = archProfile(porchLen, 1.0);
    final frontInner = archProfile(porchLen + 0.01, 0.82);

    for (var i = 0; i < backArch.length - 1; i++) {
      final segCen = (frontArch[i] + frontArch[i + 1]) * 0.5;
      final outHint =
          (segCen - (porchOrigin + dDir * porchLen + V3.up * 0.16)).normalized();
      b.orientedPoly(
        [backArch[i], backArch[i + 1], frontArch[i + 1], frontArch[i]],
        outHint,
        i.isEven ? domeCanvasLight : domeCanvasMid,
      );
      b.orientedPoly(
        [frontInner[i], frontArch[i], frontArch[i + 1], frontInner[i + 1]],
        dDir,
        domeWood,
        depthBias: 0.018,
      );
    }
    b.obox(
      porchOrigin - dRight * archHalfW - V3.up * baseRingH,
      dRight,
      V3.up,
      dDir,
      archHalfW * 2,
      baseRingH + 0.01,
      porchLen + 0.05,
      side: domeWood,
      top: domeFloor,
    );

    // -------------------------------------------------------------------------
    // 3. RIGHT SIDE: HORIZONTAL CEDAR WOOD-SLAT TINY CABIN
    //    Centered at (+0.78, discH, +0.58) -> appears cleanly on the RIGHT
    //    (cam.x = +0.96, cam.z = -0.14) side-by-side with the dome on the LEFT!
    //    Its -X long wall faces front-left right toward the open center plaza
    //    showing the glass door, 2-step light pine porch, & 2 terracotta pots!
    // -------------------------------------------------------------------------
    const double cabX0 = 0.28;
    const double cabX1 = 1.28; // width = 1.00
    const double cabZ0 = -0.20;
    const double cabZ1 = 1.36; // length = 1.56
    const double pierH = 0.13;
    const double cabY0 = discH + pierH;
    const double cabY1 = cabY0 + 1.24;
    final double cabH = cabY1 - cabY0;

    // Short cedar corner pier legs raising cabin off concrete disc
    const double legS = 0.11;
    final legCoords = [
      (cabX0 + 0.04, cabZ0 + 0.04),
      (cabX1 - 0.04 - legS, cabZ0 + 0.04),
      (cabX0 + 0.04, cabZ1 - 0.04 - legS),
      (cabX1 - 0.04 - legS, cabZ1 - 0.04 - legS),
    ];
    for (final lg in legCoords) {
      b.box(lg.$1, lg.$1 + legS, discH, cabY0, lg.$2, lg.$2 + legS,
          side: cedarDark, top: cedarDark);
    }

    // Cabin cast shadow hull
    b.shadows.add([
      V3(cabX0, cabY0, cabZ0),
      V3(cabX1, cabY0, cabZ0),
      V3(cabX1, cabY0, cabZ1),
      V3(cabX0, cabY0, cabZ1),
      V3(cabX0, cabY1, cabZ0),
      V3(cabX1, cabY1, cabZ0),
      V3(cabX1, cabY1, cabZ1),
      V3(cabX0, cabY1, cabZ1),
    ]);

    // Build all 4 cabin walls directly from horizontal cedar plank panels
    final cabFront = Facade(V3(cabX0, cabY0, cabZ0), const V3(0, 0, 1),
        const V3(-1, 0, 0), cabZ1 - cabZ0, cabH);
    final cabEnd = Facade(V3(cabX0, cabY0, cabZ1), const V3(1, 0, 0),
        const V3(0, 0, 1), cabX1 - cabX0, cabH);
    final cabBack = Facade(V3(cabX1, cabY0, cabZ1), const V3(0, 0, -1),
        const V3(1, 0, 0), cabZ1 - cabZ0, cabH);
    final cabBackEnd = Facade(V3(cabX1, cabY0, cabZ0), const V3(-1, 0, 0),
        const V3(0, 0, -1), cabX1 - cabX0, cabH);

    void cedarPlanks(Facade f, double u0, double u1, double v0, double v1) {
      const double plankStep = 0.088;
      var v = v0;
      var row = 0;
      while (v < v1 - 0.002) {
        final vn = math.min(v1, v + plankStep);
        final plankMat = Mat(
          row.isEven ? cedarA.color : cedarB.color,
          edge: 0.22,
          edgeDarken: 0.58,
        );
        b.fWall(f, u0, u1, v, vn, plankMat);
        v = vn;
        row++;
      }
    }

    // Front-left (-X) long wall: cedar planks flanking the tall glass door
    const double dU0 = 0.88;
    const double dU1 = 1.32;
    const double dV1 = 0.94;
    cedarPlanks(cabFront, 0.0, dU0, 0.0, cabH);
    cedarPlanks(cabFront, dU0, dU1, dV1, cabH);
    cedarPlanks(cabFront, dU1, cabFront.w, 0.0, cabH);
    final doorHost = b.fCell(cabFront, dU0, dU1, 0.0, dV1, frameCharcoal);
    b.fKid(doorHost, cabFront, dU0 + 0.042, dU1 - 0.042, 0.042, dV1 - 0.042,
        cabinDoorGlass,
        d: 0.005);
    b.fKid(doorHost, cabFront, dU0 + 0.055, dU0 + 0.105, 0.44, 0.48,
        const Mat(Color(0xFFE5E7EA)),
        d: 0.010);

    // Front-right (+Z) short end wall: horizontal rectangular glass window!
    const double wU0 = 0.15;
    const double wU1 = 0.85;
    const double wV0 = 0.56;
    const double wV1 = 0.94;
    cedarPlanks(cabEnd, 0.0, cabEnd.w, 0.0, wV0);
    cedarPlanks(cabEnd, 0.0, cabEnd.w, wV1, cabH);
    cedarPlanks(cabEnd, 0.0, wU0, wV0, wV1);
    cedarPlanks(cabEnd, wU1, cabEnd.w, wV0, wV1);
    final endWin = b.fCell(cabEnd, wU0, wU1, wV0, wV1, frameCharcoal);
    b.fKid(endWin, cabEnd, wU0 + 0.036, wU1 - 0.036, wV0 + 0.036, wV1 - 0.036,
        cabinGlass,
        d: 0.005);

    // Back-right (+X) long wall: continuous warm cedar planks
    cedarPlanks(cabBack, 0.0, cabBack.w, 0.0, cabH);

    // Back-left (-Z) short end wall: matching horizontal window for 360° beauty
    cedarPlanks(cabBackEnd, 0.0, cabBackEnd.w, 0.0, wV0);
    cedarPlanks(cabBackEnd, 0.0, cabBackEnd.w, wV1, cabH);
    cedarPlanks(cabBackEnd, 0.0, wU0, wV0, wV1);
    cedarPlanks(cabBackEnd, wU1, cabBackEnd.w, wV0, wV1);
    final backWin = b.fCell(cabBackEnd, wU0, wU1, wV0, wV1, frameCharcoal);
    b.fKid(backWin, cabBackEnd, wU0 + 0.036, wU1 - 0.036, wV0 + 0.036,
        wV1 - 0.036, cabinGlass,
        d: 0.005);

    // Slatted cedar roof deck + raised cedar parapet rails
    const int roofPlanks = 12;
    final double rpStep = (cabZ1 - cabZ0) / roofPlanks;
    for (var i = 0; i < roofPlanks; i++) {
      final rz0 = cabZ0 + i * rpStep;
      b.poly(
        [
          V3(cabX0, cabY1 + 0.004, rz0),
          V3(cabX1, cabY1 + 0.004, rz0),
          V3(cabX1, cabY1 + 0.004, rz0 + rpStep - 0.010),
          V3(cabX0, cabY1 + 0.004, rz0 + rpStep - 0.010),
        ],
        V3.up,
        Mat(
          i.isEven ? const Color(0xFFCF925F) : const Color(0xFFC58855),
          edge: 0.18,
          edgeDarken: 0.55,
        ),
      );
    }
    b.box(cabX0 - 0.02, cabX1 + 0.02, cabY1, cabY1 + 0.065, cabZ0 - 0.02,
        cabZ0 + 0.06,
        side: cedarB, top: cedarRoof);
    b.box(cabX0 - 0.02, cabX1 + 0.02, cabY1, cabY1 + 0.065, cabZ1 - 0.06,
        cabZ1 + 0.02,
        side: cedarB, top: cedarRoof);
    b.box(cabX0 - 0.02, cabX0 + 0.05, cabY1, cabY1 + 0.045, cabZ0 + 0.06,
        cabZ1 - 0.06,
        side: cedarB, top: cedarRoof);
    b.box(cabX1 - 0.05, cabX1 + 0.02, cabY1, cabY1 + 0.045, cabZ0 + 0.06,
        cabZ1 - 0.06,
        side: cedarB, top: cedarRoof);

    // 2-Step Light Pine Wooden Porch Deck (100% front-and-center in front of door!)
    b.fBox(cabFront, 0.76, 1.56, -pierH + 0.08, 0.02, 0.0, 0.44,
        side: pineSide, top: pineTop, shadow: true, shared: false, cell: 0.30);
    b.fBox(cabFront, 0.76, 1.56, -pierH, -pierH + 0.08, 0.44, 0.68,
        side: pineSide, top: pineTop, shared: false, cell: 0.30);

    // -------------------------------------------------------------------------
    // 4. LUSH SHRUBS BETWEEN DOME & CABIN + 2 TERRACOTTA ORNAMENTAL-GRASS POTS
    //    Screen-aligned:
    //    - Back center gap (cam.x ≈ 0.0, cam.z ≈ -0.68) -> world (+0.48, -0.48)
    //    - Mid center gap (cam.x ≈ 0.0, cam.z ≈ +0.16)  -> world (-0.11, +0.11)
    //    - Front terracotta pots right beside pine steps & dome arch ->
    //      world (-0.30, +0.52) and (-0.54, +0.44)
    // -------------------------------------------------------------------------
    const stayGreens = [
      Color(0xFF536638),
      Color(0xFF637743),
      Color(0xFF42532B),
      Color(0xFF748850),
    ];
    // Tall olive bush tucked behind the gap between dome and cabin
    b.bush(V3(0.24, discH, -0.74), 0.36, 301,
        palette: stayGreens, heightScale: 1.40, shadow: true);
    b.bush(V3(0.06, discH, -0.42), 0.25, 302,
        palette: stayGreens, heightScale: 1.12);
    // Lush shrubs nestled right between dome right edge and cabin front wall
    b.bush(V3(-0.08, discH, 0.16), 0.25, 303,
        palette: stayGreens, heightScale: 0.96, shadow: true);
    b.bush(V3(-0.16, discH, 0.42), 0.19, 304,
        palette: stayGreens, heightScale: 0.86);

    // 2 signature warm terracotta pots with feathery olive-green ornamental grass
    // sitting prominently right at front-center next to the 2-step pine porch!
    b.pottedPlant(
      V3(-0.34, discH, 0.56),
      potRadius: 0.12,
      potHeight: 0.20,
      potColor: const Color(0xFFAA5D40),
      seed: 401,
      ornamentalGrass: true,
    );
    b.pottedPlant(
      V3(-0.56, discH, 0.42),
      potRadius: 0.102,
      potHeight: 0.17,
      potColor: const Color(0xFF9F5439),
      seed: 409,
      ornamentalGrass: true,
    );

    return b.build(
      'stay',
      radius: 2.74,
      height: 1.85,
      homeYaw: 0.785,
      groundY: discH,
      pitch: 0.52,
    );
  }
}
