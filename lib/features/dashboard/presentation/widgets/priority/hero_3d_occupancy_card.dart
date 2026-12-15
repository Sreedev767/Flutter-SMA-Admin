import 'dart:math' as math;
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../../../../core/design/design.dart';
import '../../../../../core/security/permissions/permission_gate.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../../infrastructure/dtos/dashboard_dtos.dart';

/// Interactive 3D-Feel Layered Perspective Hero Card (Zero Glassmorphism).
/// - Subtle `Matrix4` perspective tilt responding to press/pan with crisp return.
/// - Refined DormIn iOS tonal gradient.
/// - Live animated Occupancy Ring (Occupied % + Occupied / Vacant / Notice counts).
/// - Today's Revenue Collected vs. Pending Dues strictly wrapped in `PermissionGate`
///   so Staff without financial permission see clean operational counts instead.
class Hero3DOccupancyCard extends StatefulWidget {
  final DashboardOverviewDto? overview;
  final String propertyName;
  final VoidCallback? onOccupancyTap;
  final VoidCallback? onRevenueTap;

  const Hero3DOccupancyCard({
    super.key,
    required this.overview,
    required this.propertyName,
    this.onOccupancyTap,
    this.onRevenueTap,
  });

  @override
  State<Hero3DOccupancyCard> createState() => _Hero3DOccupancyCardState();
}

class _Hero3DOccupancyCardState extends State<Hero3DOccupancyCard> {
  double _targetTiltX = 0.0;
  double _targetTiltY = 0.0;
  bool _isPressed = false;

  void _updateTilt(Offset localPosition, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final dx = ((localPosition.dx / size.width) - 0.5) * 2.0;
    final dy = ((localPosition.dy / size.height) - 0.5) * 2.0;
    setState(() {
      _targetTiltY = (dx.clamp(-1.0, 1.0)) * 0.065;
      _targetTiltX = -(dy.clamp(-1.0, 1.0)) * 0.055;
      _isPressed = true;
    });
  }

  void _resetTilt() {
    if (_targetTiltX != 0.0 || _targetTiltY != 0.0 || _isPressed) {
      setState(() {
        _targetTiltX = 0.0;
        _targetTiltY = 0.0;
        _isPressed = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final isDark = c.isDark;
    final data = widget.overview ?? const DashboardOverviewDto();
    final occupancyPct = data.computedOccupancyPercent;

    final heroGradient = isDark
        ? LinearGradient(
            colors: [
              c.brandContainer,
              c.surface,
              Color.lerp(c.surface, c.background, 0.35)!,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : c.brandGradient;

    final shape = SmoothRectangleBorder(
      borderRadius: DesignRadii.smooth(DesignRadii.sheet),
      side: BorderSide(
        color: isDark
            ? c.brandPrimary.withValues(alpha: 0.28)
            : c.onBrand.withValues(alpha: 0.16),
        width: 1,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onPanDown: (details) {
            final box = context.findRenderObject() as RenderBox?;
            if (box != null) {
              _updateTilt(details.localPosition, box.size);
            }
          },
          onPanUpdate: (details) {
            final box = context.findRenderObject() as RenderBox?;
            if (box != null) {
              _updateTilt(details.localPosition, box.size);
            }
          },
          onPanEnd: (_) => _resetTilt(),
          onPanCancel: _resetTilt,
          onTap: () {
            HapticFeedback.lightImpact();
            _resetTilt();
            widget.onOccupancyTap?.call();
          },
          child: TweenAnimationBuilder<Offset>(
            tween: Tween<Offset>(
              begin: Offset.zero,
              end: Offset(_targetTiltX, _targetTiltY),
            ),
            duration: DesignMotion.resolve(
              context,
              _isPressed ? DesignMotion.instant : DesignMotion.normal,
            ),
            curve: DesignMotion.standard,
            builder: (context, tilt, child) {
              final matrix = Matrix4.identity()
                ..setEntry(3, 2, 0.0014)
                ..rotateX(tilt.dx)
                ..rotateY(tilt.dy);

              return AnimatedScale(
                scale: _isPressed ? 0.988 : 1.0,
                duration: DesignMotion.resolve(context, DesignMotion.fast),
                curve: DesignMotion.standard,
                child: Transform(
                  alignment: Alignment.center,
                  transform: matrix,
                  child: child,
                ),
              );
            },
            child: Container(
              decoration: ShapeDecoration(
                gradient: heroGradient,
                shape: shape,
                shadows: isDark
                    ? DesignElevation.floating(isDark: true)
                    : DesignElevation.brandGlow(isDark: false),
              ),
              padding: const EdgeInsets.all(DesignSpacing.s20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: Live Occupancy Ring + Bed Status Counts
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _AnimatedOccupancyRing(
                        percent: occupancyPct,
                        isDarkHero: isDark,
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'LIVE OCCUPANCY',
                              style: t.caption.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: c.onBrand.withValues(alpha: 0.78),
                              ),
                            ),
                            const SizedBox(height: DesignSpacing.s4),
                            Text(
                              '${data.occupiedBeds} of ${data.totalBeds} beds filled',
                              style: t.titleSmall.copyWith(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.35,
                                color: c.onBrand,
                              ),
                            ),
                            const SizedBox(height: DesignSpacing.s12),
                            Row(
                              children: [
                                _BedPillStat(
                                  label: 'Occupied',
                                  value: '${data.occupiedBeds}',
                                  dotColor: c.success.accent,
                                ),
                                const SizedBox(width: DesignSpacing.s8),
                                _BedPillStat(
                                  label: 'Vacant',
                                  value: '${data.vacantBeds}',
                                  dotColor: c.onBrand,
                                ),
                                const SizedBox(width: DesignSpacing.s8),
                                _BedPillStat(
                                  label: 'Notice',
                                  value: '${data.noticeBeds}',
                                  dotColor: c.warning.accent,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),
                  Container(
                    height: 0.75,
                    color: c.onBrand.withValues(alpha: 0.16),
                  ),
                  const SizedBox(height: DesignSpacing.s16),

                  // Financial row strictly gated via PermissionGate; Staff without
                  // OWNER_ANALYTICS see clean operational arrival/departure metrics instead.
                  PermissionGate(
                    capability: 'OWNER_ANALYTICS',
                    loadingFallback: _OperationalFallbackRow(data: data),
                    lockedFallback: _OperationalFallbackRow(data: data),
                    child: GestureDetector(
                      onTap: widget.onRevenueTap,
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        children: [
                          Expanded(
                            child: _HeroMetricColumn(
                              icon: CupertinoIcons.arrow_down_left_circle_fill,
                              iconColor: c.statusPaid.accent,
                              label: "Today's Collection",
                              value: CurrencyFormatter.compact(
                                data.todayRevenue,
                              ),
                            ),
                          ),
                          Container(
                            width: 0.75,
                            height: 36,
                            color: c.onBrand.withValues(alpha: 0.18),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _HeroMetricColumn(
                              icon: CupertinoIcons.clock_fill,
                              iconColor: c.warning.accent,
                              label: 'Pending Dues',
                              value: CurrencyFormatter.compact(
                                data.pendingDues,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OperationalFallbackRow extends StatelessWidget {
  final DashboardOverviewDto data;

  const _OperationalFallbackRow({required this.data});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    return Row(
      children: [
        Expanded(
          child: _HeroMetricColumn(
            icon: CupertinoIcons.person_2_fill,
            iconColor: c.onBrand,
            label: 'Active Residents',
            value: '${data.activeGuests}',
          ),
        ),
        Container(
          width: 0.75,
          height: 36,
          color: c.onBrand.withValues(alpha: 0.18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _HeroMetricColumn(
            icon: CupertinoIcons.arrow_right_arrow_left_circle_fill,
            iconColor: c.statusPaid.accent,
            label: "Today's Movements",
            value: '${data.todayCheckIns} in · ${data.todayCheckOuts} out',
          ),
        ),
      ],
    );
  }
}

class _HeroMetricColumn extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _HeroMetricColumn({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: iconColor),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.caption.copyWith(
                  color: c.onBrand.withValues(alpha: 0.78),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: DesignSpacing.s4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.moneyTitle.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: c.onBrand,
          ),
        ),
      ],
    );
  }
}

class _BedPillStat extends StatelessWidget {
  final String label;
  final String value;
  final Color dotColor;

  const _BedPillStat({
    required this.label,
    required this.value,
    required this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DesignSpacing.s8,
          vertical: 6,
        ),
        decoration: DesignRadii.decoration(
          color: c.scrim.withValues(alpha: 0.35),
          radius: 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: DesignSpacing.s4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.caption.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: c.onBrand.withValues(alpha: 0.78),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: t.bodyStrong.copyWith(
                fontWeight: FontWeight.w800,
                color: c.onBrand,
              ).tabular,
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedOccupancyRing extends StatelessWidget {
  final double percent;
  final bool isDarkHero;

  const _AnimatedOccupancyRing({
    required this.percent,
    required this.isDarkHero,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final clamped = percent.clamp(0.0, 100.0);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: clamped),
      duration: DesignMotion.resolve(context, const Duration(milliseconds: 780)),
      curve: DesignMotion.standard,
      builder: (context, value, _) {
        return SizedBox(
          width: 88,
          height: 88,
          child: CustomPaint(
            painter: _OccupancyRingPainter(
              progress: value / 100.0,
              trackColor: c.onBrand.withValues(alpha: 0.20),
              progressColor: isDarkHero ? c.brandPrimary : c.onBrand,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${value.round()}%',
                    style: t.moneyTitle.copyWith(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: c.onBrand,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Filled',
                    style: t.caption.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: c.onBrand.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OccupancyRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;

  const _OccupancyRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 8.0;
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
    if (sweepAngle > 0.001) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OccupancyRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}
