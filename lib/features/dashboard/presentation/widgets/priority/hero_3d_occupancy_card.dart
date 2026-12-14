import 'dart:math' as math;
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/design_system/design_system.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final data = widget.overview ?? const DashboardOverviewDto();
    final occupancyPct = data.computedOccupancyPercent;

    final heroGradient = isDark
        ? const LinearGradient(
            colors: [Color(0xFF28131B), Color(0xFF1C1C1E), Color(0xFF171719)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFFE11D48), Color(0xFFBE123C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    final shape = SmoothRectangleBorder(
      borderRadius: AppShapes.smoothRadius(24),
      side: BorderSide(
        color: isDark
            ? AppColors.brandRose.withValues(alpha: 0.28)
            : Colors.white.withValues(alpha: 0.16),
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
            duration: Duration(milliseconds: _isPressed ? 90 : 280),
            curve: Curves.easeOutCubic,
            builder: (context, tilt, child) {
              final matrix = Matrix4.identity()
                ..setEntry(3, 2, 0.0014)
                ..rotateX(tilt.dx)
                ..rotateY(tilt.dy);

              return AnimatedScale(
                scale: _isPressed ? 0.988 : 1.0,
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOutCubic,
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
                shadows: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withValues(alpha: 0.45)
                        : AppColors.brandRoseGradientEnd.withValues(
                            alpha: 0.26,
                          ),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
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
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: Colors.white.withValues(alpha: 0.78),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${data.occupiedBeds} of ${data.totalBeds} beds filled',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.35,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                _BedPillStat(
                                  label: 'Occupied',
                                  value: '${data.occupiedBeds}',
                                  dotColor: AppColors.appleGreen,
                                ),
                                const SizedBox(width: 8),
                                _BedPillStat(
                                  label: 'Vacant',
                                  value: '${data.vacantBeds}',
                                  dotColor: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                _BedPillStat(
                                  label: 'Notice',
                                  value: '${data.noticeBeds}',
                                  dotColor: AppColors.appleOrange,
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
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                  const SizedBox(height: 16),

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
                              iconColor: AppColors.appleGreenDark,
                              label: "Today's Collection",
                              value: CurrencyFormatter.compact(
                                data.todayRevenue,
                              ),
                            ),
                          ),
                          Container(
                            width: 0.75,
                            height: 36,
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _HeroMetricColumn(
                              icon: CupertinoIcons.clock_fill,
                              iconColor: AppColors.appleOrangeDark,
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
    return Row(
      children: [
        Expanded(
          child: _HeroMetricColumn(
            icon: CupertinoIcons.person_2_fill,
            iconColor: Colors.white,
            label: 'Active Residents',
            value: '${data.activeGuests}',
          ),
        ),
        Container(
          width: 0.75,
          height: 36,
          color: Colors.white.withValues(alpha: 0.18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _HeroMetricColumn(
            icon: CupertinoIcons.arrow_right_arrow_left_circle_fill,
            iconColor: AppColors.appleGreenDark,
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
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: Colors.white,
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
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: AppShapes.decoration(
          color: Colors.black.withValues(alpha: 0.22),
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
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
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
    final clamped = percent.clamp(0.0, 100.0);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: clamped),
      duration: const Duration(milliseconds: 780),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: 88,
          height: 88,
          child: CustomPaint(
            painter: _OccupancyRingPainter(
              progress: value / 100.0,
              trackColor: Colors.white.withValues(alpha: 0.20),
              progressColor: isDarkHero ? AppColors.brandRose : Colors.white,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${value.round()}%',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Filled',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.75),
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
