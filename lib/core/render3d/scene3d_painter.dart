import 'dart:math' as math;
import 'dart:ui';

import 'mesh3d.dart';

/// Software 3D renderer for [Model3D] on Flutter's Canvas:
/// orthographic turntable camera, Lambert + hemisphere lighting, local
/// painter's-algorithm depth sorting, decals, line work and a soft cast
/// shadow. No WebView, no WebGL, no native plugin: identical on Android, iOS
/// and Web.
class Scene3DPainter extends CustomPainterLike {
  final Model3D model;
  final double yaw;
  final double? pitch;
  final bool isDark;
  Scene3DPainter({
    required this.model,
    required this.yaw,
    this.pitch,
    this.isDark = false,
  });

  // Light direction in camera space (towards the light) and the cast-shadow
  // direction (away from the light, tuned to fall right/forward like the
  // reference renders).
  static const V3 _light = V3(-0.42, 0.84, 0.36);
  static const V3 _fill = V3(0.70, 0.25, 0.55);
  static const V3 _shadowDir = V3(0.62, -0.78, 0.30);

  @override
  void paint(Canvas canvas, Size size) {
    final cy = math.cos(yaw), sy = math.sin(yaw);
    final effectivePitch = pitch ?? model.pitch;
    final cp = math.cos(effectivePitch), sp = math.sin(effectivePitch);

    final r = model.radius;
    final h = model.height;
    final scale = math.min(
      size.width * 0.90 / (2 * r),
      size.height * 0.90 / (h * cp + 2 * r * sp),
    );
    final cx = size.width / 2;
    final cyScreen = size.height / 2 + (h * cp / 2) * scale;

    // camera-space transform ------------------------------------------------
    V3 cam(V3 p) {
      final x1 = p.x * cy + p.z * sy;
      final z1 = -p.x * sy + p.z * cy;
      return V3(x1, p.y * cp - z1 * sp, p.y * sp + z1 * cp);
    }

    V3 camN(V3 n) {
      final x1 = n.x * cy + n.z * sy;
      final z1 = -n.x * sy + n.z * cy;
      return V3(x1, n.y * cp - z1 * sp, n.y * sp + z1 * cp);
    }

    Offset scr(V3 c) => Offset(cx + c.x * scale, cyScreen - c.y * scale);

    final lightN = _light.normalized();
    final fillN = _fill.normalized();

    Color shade(Color base, V3 n, double worldY, Mat m) {
      if (m.unlit) return base;
      final lam = math.max(0.0, n.dot(lightN));
      final fil = math.max(0.0, n.dot(fillN));
      final ao = 0.90 + 0.10 * math.min(1.0, math.max(0.0, worldY / (h * 0.30)));
      var b = (0.66 + 0.46 * lam + 0.10 * fil) * ao;
      if (isDark) b *= 0.94;
      final a = base.a;
      if (b <= 1.0) {
        return Color.from(
          alpha: a,
          red: base.r * b,
          green: base.g * b,
          blue: base.b * b,
        );
      }
      final t = math.min(1.0, (b - 1.0) * 1.1);
      return Color.from(
        alpha: a,
        red: base.r + (1 - base.r) * t,
        green: base.g + (1 - base.g) * t,
        blue: base.b + (1 - base.b) * t,
      );
    }

    // ---------------------------------------------------------- collect faces
    final ground = <_Draw>[];
    final items = <_Draw>[];

    void collect(Poly p, List<_Draw> into, {double? forcedDepth}) {
      var nc = camN(p.n);
      if (p.mat.doubleSided) {
        if (nc.z.abs() <= 0.01) return;
        if (nc.z < 0) nc = -nc;
      } else if (nc.z <= 0.015) {
        return;
      }
      final sc = cam(p.sortPt);
      final d = _Draw.poly(p, nc, (forcedDepth ?? sc.z) + p.depthBias);
      into.add(d);
    }

    for (final p in model.polys) {
      collect(p, p.ground ? ground : items);
    }
    for (final s in model.segs) {
      final mid = cam((s.a + s.b) * 0.5);
      items.add(_Draw.seg(s, mid.z + 0.012));
    }

    ground.sort((a, b) {
      final c = a.poly!.sortPt.y.compareTo(b.poly!.sortPt.y);
      return c != 0 ? c : a.depth.compareTo(b.depth);
    });
    items.sort((a, b) => a.depth.compareTo(b.depth));

    // ------------------------------------------------------------ paint pass
    final fill = Paint()..style = PaintingStyle.fill..isAntiAlias = true;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    void drawPoly(Poly p, V3 nc) {
      final path = Path();
      for (var i = 0; i < p.pts.length; i++) {
        final o = scr(cam(p.pts[i]));
        if (i == 0) {
          path.moveTo(o.dx, o.dy);
        } else {
          path.lineTo(o.dx, o.dy);
        }
      }
      path.close();
      final worldY = p.sortPt.y - model.groundY;
      final c = shade(p.mat.color, nc, worldY, p.mat);
      fill.color = c;
      canvas.drawPath(path, fill);
      if (p.mat.edge > 0) {
        final darken = p.mat.edgeDarken ?? 0.45;
        line
          ..color = Color.from(
            alpha: p.mat.edge,
            red: c.r * darken,
            green: c.g * darken,
            blue: c.b * darken,
          )
          ..strokeWidth = 0.7;
        canvas.drawPath(path, line);
      } else if (c.a >= 0.99) {
        line
          ..color = c
          ..strokeWidth = 0.55;
        canvas.drawPath(path, line);
      }
      for (final k in p.kids) {
        drawPoly(k, nc);
      }
    }

    // Soft studio contact shadow underneath plinth / diorama disc -----------
    if (model.baseShadows.isNotEmpty) {
      _paintShadowSet(
        canvas,
        size,
        model.baseShadows,
        0.0,
        cam,
        scr,
        cp,
        sp,
        opacity: isDark ? 0.30 : 0.14,
        sigmaX: 5.5,
        sigmaY: 4.5,
      );
    }

    for (final d in ground) {
      drawPoly(d.poly!, d.nc!);
    }

    // Soft cast shadow on the ground / plinth plane -------------------------
    _paintShadowSet(
      canvas,
      size,
      model.shadows,
      model.groundY,
      cam,
      scr,
      cp,
      sp,
      opacity: isDark ? 0.34 : 0.16,
      sigmaX: 4.2,
      sigmaY: 3.4,
    );

    for (final d in items) {
      if (d.poly != null) {
        drawPoly(d.poly!, d.nc!);
      } else {
        final s = d.seg!;
        line
          ..color = s.color
          ..strokeWidth = math.max(0.7, s.width * scale);
        canvas.drawLine(scr(cam(s.a)), scr(cam(s.b)), line);
      }
    }
  }

  void _paintShadowSet(
    Canvas canvas,
    Size size,
    List<List<V3>> solids,
    double planeY,
    V3 Function(V3) cam,
    Offset Function(V3) scr,
    double cp,
    double sp, {
    required double opacity,
    required double sigmaX,
    required double sigmaY,
  }) {
    if (solids.isEmpty) return;
    final d = _shadowDir.normalized();
    final denom = d.y * cp + d.z * sp;
    if (denom >= -0.05) return;

    final union = Path();
    for (final solid in solids) {
      final pts = <Offset>[];
      for (final p in solid) {
        final c = cam(p);
        final wy = c.y * cp + c.z * sp;
        final t = (planeY - wy) / denom;
        final g = V3(c.x + d.x * t, c.y + d.y * t, c.z + d.z * t);
        pts.add(scr(g));
      }
      final hull = _convexHull(pts);
      if (hull.length < 3) continue;
      union.addPolygon(hull, true);
    }
    final bounds = Offset.zero & size;
    canvas.saveLayer(
      bounds.inflate(24),
      Paint()
        ..color = Color.fromRGBO(20, 22, 30, opacity)
        ..imageFilter = ImageFilter.blur(sigmaX: sigmaX, sigmaY: sigmaY),
    );
    canvas.drawPath(
      union,
      Paint()
        ..color = const Color(0xFF000000)
        ..isAntiAlias = true,
    );
    canvas.restore();
  }

  static List<Offset> _convexHull(List<Offset> pts) {
    if (pts.length < 3) return pts;
    final p = [...pts]..sort(
        (a, b) => a.dx != b.dx ? a.dx.compareTo(b.dx) : a.dy.compareTo(b.dy));
    double cross(Offset o, Offset a, Offset b) =>
        (a.dx - o.dx) * (b.dy - o.dy) - (a.dy - o.dy) * (b.dx - o.dx);
    final lower = <Offset>[];
    for (final q in p) {
      while (lower.length >= 2 &&
          cross(lower[lower.length - 2], lower.last, q) <= 0) {
        lower.removeLast();
      }
      lower.add(q);
    }
    final upper = <Offset>[];
    for (final q in p.reversed) {
      while (upper.length >= 2 &&
          cross(upper[upper.length - 2], upper.last, q) <= 0) {
        upper.removeLast();
      }
      upper.add(q);
    }
    lower.removeLast();
    upper.removeLast();
    return [...lower, ...upper];
  }

  @override
  bool shouldRepaint(covariant Scene3DPainter old) =>
      old.yaw != yaw ||
      old.model != model ||
      old.pitch != pitch ||
      old.isDark != isDark;
}

class _Draw {
  final Poly? poly;
  final V3? nc;
  final Seg? seg;
  final double depth;
  _Draw.poly(this.poly, this.nc, this.depth) : seg = null;
  _Draw.seg(this.seg, this.depth)
      : poly = null,
        nc = null;
}

/// Tiny shim so this file has no dependency on `package:flutter` — the real
/// widget layer wraps it in a `CustomPainter` (see `property_3d_view.dart`).
abstract class CustomPainterLike {
  void paint(Canvas canvas, Size size);
  bool shouldRepaint(covariant CustomPainterLike old);
}
