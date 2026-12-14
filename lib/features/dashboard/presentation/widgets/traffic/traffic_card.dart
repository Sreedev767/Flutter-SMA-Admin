import 'package:flutter/material.dart';
import '../../../../../core/theme/dashboard_design_tokens.dart';
import '../../../../../core/widgets/figma_inner_shadow_painter.dart';
import '../../../domain/entities/traffic_metric.dart';

/// Today's Traffic Card matching Figma specs:
/// - Container radius 22px, theme-aware surface (#09090A in dark, #FFFFFF in light)
/// - 3D PNG Calendar asset icon
/// - Counter number animation
/// - Right #FF383C circular arrow CTA
class TrafficCard extends StatefulWidget {
  final TrafficMetric metric;
  final VoidCallback? onTap;

  const TrafficCard({
    super.key,
    required this.metric,
    this.onTap,
  });

  @override
  State<TrafficCard> createState() => _TrafficCardState();
}

class _TrafficCardState extends State<TrafficCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final metric = widget.metric;
    final bool isPng = metric.assetPath.endsWith('.png');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark
        ? (_isHovered ? const Color(0xFF242428) : DashboardColors.cardDark)
        : (_isHovered ? const Color(0xFFF1F5F9) : Colors.white);
    final countColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: CustomPaint(
          painter: FigmaInnerShadowPainter(
            borderRadius: DashboardRadius.dashboardCards,
            backgroundColor: cardBg,
            isDarkMode: isDark,
          ),
          child: Container(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top Row: 3D PNG Calendar Icon + Number + Red Arrow CTA
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // 3D Calendar PNG asset or styled container
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF24262B) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: isPng
                                ? Image.asset(
                                    metric.assetPath,
                                    width: 36,
                                    height: 36,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Icon(
                                      metric.isCheckIn
                                          ? Icons.login_rounded
                                          : Icons.logout_rounded,
                                      color: metric.isCheckIn
                                          ? DashboardColors.primaryAccent
                                          : DashboardColors.orangeBadge,
                                      size: 20,
                                    ),
                                  )
                                : Icon(
                                    metric.isCheckIn
                                        ? Icons.login_rounded
                                        : Icons.logout_rounded,
                                    color: metric.isCheckIn
                                        ? DashboardColors.primaryAccent
                                        : DashboardColors.orangeBadge,
                                    size: 20,
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        TweenAnimationBuilder<int>(
                          tween: IntTween(begin: 0, end: metric.count),
                          duration: const Duration(milliseconds: 800),
                          builder: (context, value, _) {
                            return Text(
                              '$value',
                              style: TextStyle(
                                color: countColor,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Hanken Grotesk',
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                  // Right #FF383C Arrow CTA
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: DashboardColors.primaryAccent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.black,
                      size: 14,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Bottom Label: Check-in's / Check-out's
              Center(
                child: Text(
                  metric.title,
                  style: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'SF Pro',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
