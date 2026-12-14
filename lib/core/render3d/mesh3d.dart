import 'dart:math' as math;
import 'dart:ui';

/// Minimal immutable 3D vector used by the DormIn software 3D engine.
class V3 {
  final double x;
  final double y;
  final double z;
  const V3(this.x, this.y, this.z);

  static const V3 zero = V3(0, 0, 0);
  static const V3 up = V3(0, 1, 0);

  V3 operator +(V3 o) => V3(x + o.x, y + o.y, z + o.z);
  V3 operator -(V3 o) => V3(x - o.x, y - o.y, z - o.z);
  V3 operator *(double s) => V3(x * s, y * s, z * s);
  V3 operator -() => V3(-x, -y, -z);

  double dot(V3 o) => x * o.x + y * o.y + z * o.z;
  V3 cross(V3 o) => V3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get length => math.sqrt(x * x + y * y + z * z);

  V3 normalized() {
    final l = length;
    return l == 0 ? this : V3(x / l, y / l, z / l);
  }
}

/// Surface material. [unlit] surfaces ignore scene lighting (lit windows,
/// emissive glass). [edge] draws a thin darker outline for crisp details.
/// [doubleSided] renders both sides (glass balustrades, open dome shell).
class Mat {
  final Color color;
  final bool unlit;
  final double edge;
  final bool doubleSided;
  final double? edgeDarken;
  const Mat(
    this.color, {
    this.unlit = false,
    this.edge = 0,
    this.doubleSided = false,
    this.edgeDarken,
  });
}

/// A flat convex polygon with a sort anchor. Decals ([kids]) are drawn
/// immediately after their parent so they never z-fight with it.
class Poly {
  final List<V3> pts;
  final V3 n;
  final Mat mat;
  final V3 sortPt;
  final bool ground;
  final double depthBias;
  final List<Poly> kids = [];
  Poly(
    this.pts,
    this.n,
    this.mat,
    this.sortPt, {
    this.ground = false,
    this.depthBias = 0,
  });
}

/// A thin 3D line (frames, railings, struts).
class Seg {
  final V3 a;
  final V3 b;
  final Color color;
  final double width;
  Seg(this.a, this.b, this.color, this.width);
}

/// Finished, immutable model ready for [Scene3DPainter].
class Model3D {
  final String name;
  final List<Poly> polys;
  final List<Seg> segs;
  final List<List<V3>> shadows;
  final double radius; // max horizontal distance from the vertical axis
  final double height;
  final double homeYaw; // yaw (rad) that matches the reference render
  final double groundY; // height of the ground plane receiving the shadow
  final double pitch; // default architectural elevation angle (rad)
  final List<List<V3>> baseShadows; // optional soft contact shadow under plinth/disc
  const Model3D({
    required this.name,
    required this.polys,
    required this.segs,
    required this.shadows,
    required this.radius,
    required this.height,
    this.homeYaw = 0,
    this.groundY = 0,
    this.pitch = 0.54,
    this.baseShadows = const [],
  });
}

/// A vertical plane (wall) described as seen from outside:
/// [o] bottom-left corner, [u] unit vector to the right, [n] outward normal.
class Facade {
  final V3 o;
  final V3 u;
  final V3 n;
  final double w;
  final double h;
  const Facade(this.o, this.u, this.n, this.w, this.h);

  V3 pt(double uu, double vv, [double d = 0]) => V3(
        o.x + u.x * uu + n.x * d,
        o.y + vv,
        o.z + u.z * uu + n.z * d,
      );
}

/// Authoring toolkit for 3D models: boxes, facades, cylinders, spheres.
class MeshBuilder {
  final List<Poly> polys = [];
  final List<Seg> segs = [];
  final List<List<V3>> shadows = [];
  final List<List<V3>> baseShadows = [];
  final double maxCell;
  MeshBuilder({this.maxCell = 0.42});

  static V3 centroidOf(List<V3> p) {
    var x = 0.0, y = 0.0, z = 0.0;
    for (final v in p) {
      x += v.x;
      y += v.y;
      z += v.z;
    }
    final k = 1.0 / p.length;
    return V3(x * k, y * k, z * k);
  }

  Poly poly(
    List<V3> pts,
    V3 n,
    Mat m, {
    V3? sortPt,
    bool ground = false,
    double depthBias = 0,
  }) {
    final p = Poly(
      pts,
      n,
      m,
      sortPt ?? centroidOf(pts),
      ground: ground,
      depthBias: depthBias,
    );
    polys.add(p);
    return p;
  }

  /// Polygon with normal automatically oriented toward [outwardHint].
  Poly orientedPoly(
    List<V3> pts,
    V3 outwardHint,
    Mat m, {
    V3? sortPt,
    bool ground = false,
    double depthBias = 0,
  }) {
    var n = (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized();
    if (n.dot(outwardHint) < 0) n = -n;
    return poly(
      pts,
      n,
      m,
      sortPt: sortPt,
      ground: ground,
      depthBias: depthBias,
    );
  }

  /// Parallelogram face (origin [o], edges [a],[b]) auto-split into cells of
  /// at most [cell] so painter sorting stays local and accurate.
  void face(
    V3 o,
    V3 a,
    V3 b,
    V3 n,
    Mat m, {
    double? cell,
    V3? sortPt,
    bool ground = false,
    double depthBias = 0,
  }) {
    final cs = cell ?? maxCell;
    final nu = sortPt != null ? 1 : math.max(1, (a.length / cs).ceil());
    final nv = sortPt != null ? 1 : math.max(1, (b.length / cs).ceil());
    for (var i = 0; i < nu; i++) {
      for (var j = 0; j < nv; j++) {
        final a0 = a * (i / nu);
        final a1 = a * ((i + 1) / nu);
        final b0 = b * (j / nv);
        final b1 = b * ((j + 1) / nv);
        poly(
          [o + a0 + b0, o + a1 + b0, o + a1 + b1, o + a0 + b1],
          n,
          m,
          sortPt: sortPt,
          ground: ground,
          depthBias: depthBias,
        );
      }
    }
  }

  /// Oriented box. Bottom face is omitted (camera always looks down).
  void obox(
    V3 o,
    V3 ax,
    V3 ay,
    V3 az,
    double sx,
    double sy,
    double sz, {
    required Mat side,
    Mat? top,
    Mat? px,
    Mat? nx,
    Mat? pz,
    Mat? nz,
    bool shadow = false,
    double? cell,
    V3? sortPt,
    bool ground = false,
  }) {
    final ex = ax * sx;
    final ey = ay * sy;
    final ez = az * sz;
    face(o + ex, ey, ez, ax, px ?? side,
        cell: cell, sortPt: sortPt, ground: ground);
    face(o, ez, ey, -ax, nx ?? side,
        cell: cell, sortPt: sortPt, ground: ground);
    face(o + ey, ez, ex, ay, top ?? side,
        cell: cell, sortPt: sortPt, ground: ground);
    face(o + ez, ex, ey, az, pz ?? side,
        cell: cell, sortPt: sortPt, ground: ground);
    face(o, ey, ex, -az, nz ?? side,
        cell: cell, sortPt: sortPt, ground: ground);
    if (shadow) {
      shadows.add([
        o,
        o + ex,
        o + ez,
        o + ex + ez,
        o + ey,
        o + ex + ey,
        o + ez + ey,
        o + ex + ey + ez,
      ]);
    }
  }

  /// Axis-aligned box from min/max corners.
  void box(
    double x0,
    double x1,
    double y0,
    double y1,
    double z0,
    double z1, {
    required Mat side,
    Mat? top,
    Mat? px,
    Mat? nx,
    Mat? pz,
    Mat? nz,
    bool shadow = false,
    double? cell,
    V3? sortPt,
    bool ground = false,
  }) {
    obox(
      V3(x0, y0, z0),
      const V3(1, 0, 0),
      const V3(0, 1, 0),
      const V3(0, 0, 1),
      x1 - x0,
      y1 - y0,
      z1 - z0,
      side: side,
      top: top,
      px: px,
      nx: nx,
      pz: pz,
      nz: nz,
      shadow: shadow,
      cell: cell,
      sortPt: sortPt,
      ground: ground,
    );
  }

  // ---------------------------------------------------------------- facades

  /// A wall panel subdivided into sortable cells (no decals).
  void fWall(Facade f, double u0, double u1, double v0, double v1, Mat m,
      {double d = 0}) {
    face(f.pt(u0, v0, d), f.u * (u1 - u0), V3.up * (v1 - v0), f.n, m);
  }

  /// A single wall cell that can host decals via [kid].
  Poly fCell(Facade f, double u0, double u1, double v0, double v1, Mat m,
      {double d = 0}) {
    return poly(
      [f.pt(u0, v0, d), f.pt(u1, v0, d), f.pt(u1, v1, d), f.pt(u0, v1, d)],
      f.n,
      m,
    );
  }

  /// Decal glued to [host]; drawn right after it.
  void fKid(Poly host, Facade f, double u0, double u1, double v0, double v1,
      Mat m,
      {double d = 0.004}) {
    host.kids.add(
      Poly(
        [f.pt(u0, v0, d), f.pt(u1, v0, d), f.pt(u1, v1, d), f.pt(u0, v1, d)],
        f.n,
        m,
        host.sortPt,
      ),
    );
  }

  /// Box standing on a facade: u0..u1 across, v0..v1 up, d0..d1 outwards.
  void fBox(
    Facade f,
    double u0,
    double u1,
    double v0,
    double v1,
    double d0,
    double d1, {
    required Mat side,
    Mat? top,
    Mat? front,
    bool shadow = false,
    bool shared = true,
    double? cell,
  }) {
    final o = f.pt(u0, v0, d0);
    obox(
      o,
      f.u,
      V3.up,
      f.n,
      u1 - u0,
      v1 - v0,
      d1 - d0,
      side: side,
      top: top,
      pz: front,
      shadow: shadow,
      cell: cell,
      sortPt: shared ? f.pt((u0 + u1) / 2, (v0 + v1) / 2, d1) : null,
    );
  }

  // ------------------------------------------------------------- primitives

  /// Regular n-gon frustum (tapered cylinder/pot) centred on [c] (base centre).
  void frustum(
    V3 c,
    double rBottom,
    double rTop,
    double h,
    int sides,
    Mat side, {
    Mat? top,
    bool shadow = false,
    bool baseShadow = false,
    bool ground = false,
    double rotate = 0,
    bool openTop = false,
  }) {
    final ring0 = <V3>[];
    final ring1 = <V3>[];
    for (var i = 0; i < sides; i++) {
      final a = rotate + i * 2 * math.pi / sides;
      final ca = math.cos(a);
      final sa = math.sin(a);
      ring0.add(V3(c.x + ca * rBottom, c.y, c.z + sa * rBottom));
      ring1.add(V3(c.x + ca * rTop, c.y + h, c.z + sa * rTop));
    }
    final slopeY = (rBottom - rTop) / math.max(0.001, h);
    for (var i = 0; i < sides; i++) {
      final j = (i + 1) % sides;
      final am = rotate + (i + 0.5) * 2 * math.pi / sides;
      final n = V3(math.cos(am), slopeY, math.sin(am)).normalized();
      poly([ring0[i], ring0[j], ring1[j], ring1[i]], n, side, ground: ground);
    }
    if (!openTop) {
      poly(
        ring1,
        V3.up,
        top ?? side,
        sortPt: V3(c.x, c.y + h, c.z),
        ground: ground,
      );
    }
    if (shadow) shadows.add([...ring0, ...ring1]);
    if (baseShadow) baseShadows.add([...ring0, ...ring1]);
  }

  /// Regular n-gon prism (cylinder look) centred on [c] (base centre).
  void prism(
    V3 c,
    double r,
    double h,
    int sides,
    Mat side, {
    Mat? top,
    bool shadow = false,
    bool baseShadow = false,
    bool ground = false,
    double rotate = 0,
  }) {
    frustum(
      c,
      r,
      r,
      h,
      sides,
      side,
      top: top,
      shadow: shadow,
      baseShadow: baseShadow,
      ground: ground,
      rotate: rotate,
    );
  }

  /// Thin 3D beam (rectangular strut) from [a] to [b] with cross-section [thickness].
  void beam(V3 a, V3 b, double thickness, Mat mat, {double depthBias = 0.01}) {
    final dir = b - a;
    final len = dir.length;
    if (len < 1e-5) return;
    final az = dir * (1.0 / len);
    final upRef = az.y.abs() > 0.92 ? const V3(1, 0, 0) : V3.up;
    final ax = upRef.cross(az).normalized();
    final ay = az.cross(ax).normalized();
    final half = thickness * 0.5;
    final o = a - ax * half - ay * half;
    final ex = ax * thickness;
    final ey = ay * thickness;
    final ez = dir;
    final cen = (a + b) * 0.5;
    poly([o + ex, o + ex + ey, o + ex + ey + ez, o + ex + ez], ax, mat,
        sortPt: cen, depthBias: depthBias);
    poly([o, o + ez, o + ey + ez, o + ey], -ax, mat,
        sortPt: cen, depthBias: depthBias);
    poly([o + ey, o + ey + ez, o + ex + ey + ez, o + ex + ey], ay, mat,
        sortPt: cen, depthBias: depthBias);
    poly([o, o + ex, o + ex + ez, o + ez], -ay, mat,
        sortPt: cen, depthBias: depthBias);
  }

  /// Organic flat-shaded architectural shrub/bush cluster.
  void bush(
    V3 base,
    double r,
    int seed, {
    List<Color>? palette,
    double heightScale = 0.85,
    bool shadow = false,
  }) {
    final greens = palette ??
        const [
          Color(0xFF6B7F4A),
          Color(0xFF5A6E3D),
          Color(0xFF7B9056),
          Color(0xFF4C5E33),
        ];
    final lobes = 4;
    for (var i = 0; i < lobes; i++) {
      final ang = hash01(seed * 31 + i * 7) * math.pi * 2;
      final dist = i == 0 ? 0.0 : r * (0.28 + 0.30 * hash01(seed * 17 + i));
      final lr = r * (i == 0 ? 0.72 : (0.48 + 0.22 * hash01(seed * 23 + i)));
      final ly = base.y + lr * heightScale * (i == 0 ? 0.75 : 0.58);
      final c = V3(
        base.x + math.cos(ang) * dist,
        ly,
        base.z + math.sin(ang) * dist,
      );
      sphere(
        c,
        lr,
        Mat(greens[i % greens.length]),
        level: 0,
        squashY: heightScale,
        minY: base.y - 0.01,
        shadow: shadow && i == 0,
        variant: (idx) =>
            Mat(greens[(idx + i + seed) % greens.length]),
      );
    }
  }

  /// Miniature architectural tree (trunk + multi-canopy foliage crown).
  void miniTree(
    V3 base,
    double height,
    double crownRadius,
    int seed, {
    List<Color>? palette,
    bool shadow = false,
  }) {
    final trunkH = height * 0.42;
    prism(
      base,
      crownRadius * 0.14,
      trunkH,
      6,
      const Mat(Color(0xFF6F5642)),
    );
    final greens = palette ??
        const [
          Color(0xFF738B4D),
          Color(0xFF5F753E),
          Color(0xFF839B5B),
          Color(0xFF506434),
        ];
    final crownBase = V3(base.x, base.y + trunkH * 0.85, base.z);
    for (var i = 0; i < 5; i++) {
      final a = (i * 2.1) + hash01(seed + i) * 0.8;
      final rad = i == 0 ? 0.0 : crownRadius * (0.34 + 0.20 * hash01(seed * 9 + i));
      final yOff = i == 0
          ? crownRadius * 0.75
          : crownRadius * (0.35 + 0.52 * hash01(seed * 13 + i));
      final pr = crownRadius * (i == 0 ? 0.68 : (0.44 + 0.18 * hash01(seed * 19 + i)));
      sphere(
        V3(crownBase.x + math.cos(a) * rad, crownBase.y + yOff, crownBase.z + math.sin(a) * rad),
        pr,
        Mat(greens[i % greens.length]),
        level: 0,
        squashY: 0.88,
        shadow: shadow && i == 0,
        variant: (idx) => Mat(greens[(idx + i + seed) % greens.length]),
      );
    }
  }

  /// Tapered potted plant (white ceramic or terracotta pot + foliage or grass).
  void pottedPlant(
    V3 base, {
    required double potRadius,
    required double potHeight,
    required Color potColor,
    required int seed,
    bool ornamentalGrass = false,
    List<Color>? foliagePalette,
  }) {
    frustum(
      base,
      potRadius * 0.78,
      potRadius,
      potHeight,
      10,
      Mat(potColor),
      top: const Mat(Color(0xFF4A3C31)),
    );
    final topCenter = V3(base.x, base.y + potHeight * 0.92, base.z);
    if (ornamentalGrass) {
      final grassColors = foliagePalette ??
          const [
            Color(0xFF6B7B47),
            Color(0xFF7F8E55),
            Color(0xFF576638),
          ];
      bush(
        topCenter,
        potRadius * 1.15,
        seed,
        palette: grassColors,
        heightScale: 1.35,
      );
      for (var i = 0; i < 9; i++) {
        final a = i * (math.pi * 2 / 9) + hash01(seed + i) * 0.4;
        final lean = potRadius * (0.85 + 0.7 * hash01(seed * 5 + i));
        final tipH = potHeight * (1.25 + 0.85 * hash01(seed * 11 + i));
        seg(
          topCenter,
          V3(
            topCenter.x + math.cos(a) * lean,
            topCenter.y + tipH,
            topCenter.z + math.sin(a) * lean,
          ),
          grassColors[i % grassColors.length],
          0.022,
        );
      }
    } else {
      bush(
        topCenter,
        potRadius * 1.18,
        seed,
        palette: foliagePalette,
        heightScale: 1.15,
      );
    }
  }

  /// Low-poly icosphere (flat shaded foliage / dome patches).
  void sphere(
    V3 c,
    double r,
    Mat m, {
    int level = 0,
    double squashY = 1,
    double minY = -1e9,
    bool shadow = false,
    Mat Function(int i)? variant,
  }) {
    final t = (1 + math.sqrt(5)) / 2;
    var verts = <V3>[
      V3(-1, t, 0), V3(1, t, 0), V3(-1, -t, 0), V3(1, -t, 0),
      V3(0, -1, t), V3(0, 1, t), V3(0, -1, -t), V3(0, 1, -t),
      V3(t, 0, -1), V3(t, 0, 1), V3(-t, 0, -1), V3(-t, 0, 1),
    ].map((v) => v.normalized()).toList();
    var tris = <List<int>>[
      [0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11],
      [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
      [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9],
      [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1],
    ];
    for (var l = 0; l < level; l++) {
      final cache = <int, int>{};
      int mid(int a, int b) {
        final key = a < b ? a * 100000 + b : b * 100000 + a;
        final hit = cache[key];
        if (hit != null) return hit;
        verts.add(((verts[a] + verts[b]) * 0.5).normalized());
        return cache[key] = verts.length - 1;
      }

      final next = <List<int>>[];
      for (final tri in tris) {
        final a = mid(tri[0], tri[1]);
        final b = mid(tri[1], tri[2]);
        final cc = mid(tri[2], tri[0]);
        next
          ..add([tri[0], a, cc])
          ..add([tri[1], b, a])
          ..add([tri[2], cc, b])
          ..add([a, b, cc]);
      }
      tris = next;
    }
    V3 place(V3 v) => V3(c.x + v.x * r, c.y + v.y * r * squashY, c.z + v.z * r);
    var idx = 0;
    for (final tri in tris) {
      final p = [place(verts[tri[0]]), place(verts[tri[1]]), place(verts[tri[2]])];
      final cen = centroidOf(p);
      if (cen.y < minY) continue;
      var n = (p[1] - p[0]).cross(p[2] - p[0]).normalized();
      final out = cen - c;
      if (n.dot(out) < 0) n = -n;
      poly(p, n, variant != null ? variant(idx) : m);
      idx++;
    }
    if (shadow) {
      shadows.add([
        for (final v in verts) place(v),
      ]);
    }
  }

  /// A thin straight beam between two points (square section approximated by
  /// a line segment plus optional faces handled by callers).
  void seg(V3 a, V3 b, Color color, double width) {
    segs.add(Seg(a, b, color, width));
  }

  Model3D build(
    String name, {
    required double radius,
    required double height,
    double homeYaw = 0,
    double groundY = 0,
    double pitch = 0.54,
  }) {
    return Model3D(
      name: name,
      polys: polys,
      segs: segs,
      shadows: shadows,
      baseShadows: baseShadows,
      radius: radius,
      height: height,
      homeYaw: homeYaw,
      groundY: groundY,
      pitch: pitch,
    );
  }
}

/// Deterministic pseudo random helper for natural variation.
double hash01(int seed) {
  var x = seed * 374761393 + 668265263;
  x = (x ^ (x >> 13)) * 1274126177;
  x = x ^ (x >> 16);
  return (x & 0xFFFF) / 65535.0;
}

Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;
