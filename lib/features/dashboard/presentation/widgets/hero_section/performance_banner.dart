import 'dart:async';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../../core/design_system/foundation/colors/app_colors.dart';
import '../../../../../core/design_system/foundation/shapes/app_shapes.dart';
import '../../../../../core/theme/dashboard_design_tokens.dart';

/// Solid High-Contrast iOS G2 Squircle Performance Banner (Zero Glassmorphism).
class PerformanceBanner extends StatefulWidget {
  final String text;
  final int percentage;
  final VoidCallback? onTap;

  const PerformanceBanner({
    super.key,
    this.text = 'Property performance up by',
    this.percentage = 12,
    this.onTap,
  });

  @override
  State<PerformanceBanner> createState() => _PerformanceBannerState();
}

class _PerformanceBannerState extends State<PerformanceBanner> {
  late Timer _timer;
  int _currentIndex = 0;

  final List<Map<String, dynamic>> _notifications = [
    {
      'prefix': 'Property performance up by ',
      'highlight': '12%',
      'suffix': ' vs last month',
    },
    {
      'prefix': 'Occupancy reached ',
      'highlight': '92%',
      'suffix': ' this weekend',
    },
    {
      'prefix': '14 new bookings ',
      'highlight': 'registered',
      'suffix': ' today',
    },
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % _notifications.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentNotif = _notifications[_currentIndex];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 380, minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: ShapeDecoration(
            color: isDark ? AppColors.darkElevatedSurface : AppColors.lightSurface,
            shape: SmoothRectangleBorder(
              borderRadius: AppShapes.chipBorderRadius,
              side: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightGroupedSeparator,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: AppColors.appleIndigo,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text(
                    '₹',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ClipRect(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 450),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      final isIncoming = child.key == ValueKey<int>(_currentIndex);
                      final inOffset = Tween<Offset>(
                        begin: const Offset(0.0, 1.0),
                        end: Offset.zero,
                      ).animate(animation);
                      final outOffset = Tween<Offset>(
                        begin: const Offset(0.0, -1.0),
                        end: Offset.zero,
                      ).animate(animation);

                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: isIncoming ? inOffset : outOffset,
                          child: child,
                        ),
                      );
                    },
                    child: Align(
                      key: ValueKey<int>(_currentIndex),
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                            children: [
                              TextSpan(text: currentNotif['prefix'] as String),
                              TextSpan(
                                text: currentNotif['highlight'] as String,
                                style: const TextStyle(
                                  color: DashboardColors.primaryAccent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextSpan(text: currentNotif['suffix'] as String),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                CupertinoIcons.chevron_right,
                color: AppColors.appleOrange,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
