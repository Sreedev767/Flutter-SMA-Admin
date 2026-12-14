import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/design_system/foundation/radius/radius_tokens.dart';
import '../../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../domain/entities/kpi_metric.dart';

/// Horizontally swipeable KPI Carousel built on Design System tokens.
class KpiCarousel extends StatefulWidget {
  final List<KpiMetric> kpis;
  final int activeIndex;
  final ValueChanged<int>? onPageChanged;

  const KpiCarousel({
    super.key,
    required this.kpis,
    this.activeIndex = 0,
    this.onPageChanged,
  });

  @override
  State<KpiCarousel> createState() => _KpiCarouselState();
}

class _KpiCarouselState extends State<KpiCarousel> {
  late PageController _pageController;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = (widget.activeIndex / 2).floor();
    _pageController = PageController(
      initialPage: _currentPage,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int get _pageCount => (widget.kpis.length / 2).ceil();

  @override
  Widget build(BuildContext context) {
    if (widget.kpis.isEmpty) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 78,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _pageCount,
            onPageChanged: (pageIndex) {
              setState(() => _currentPage = pageIndex);
              if (widget.onPageChanged != null) {
                widget.onPageChanged!(pageIndex * 2);
              }
            },
            itemBuilder: (context, pageIndex) {
              final int firstIndex = pageIndex * 2;
              final int secondIndex = firstIndex + 1;

              final kpi1 = widget.kpis[firstIndex];
              final kpi2 = secondIndex < widget.kpis.length
                  ? widget.kpis[secondIndex]
                  : null;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(child: _buildKpiCard(context, kpi1)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: kpi2 != null
                          ? _buildKpiCard(context, kpi2)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 6),

        // Indicator Dots
        if (_pageCount > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pageCount, (index) {
              final isSelected = index == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isSelected ? 12 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: isSelected ? 0.9 : 0.3),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
      ],
    );
  }

  Widget _buildKpiCard(BuildContext context, KpiMetric kpi) {
    final bool isPng = kpi.assetPath.endsWith('.png');
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 76,
      decoration: BoxDecoration(
        borderRadius: AppRadius.borderLg,
        color: colors.surface,
        border: Border.all(color: colors.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          // Icon Container
          SizedBox(
            width: 42,
            height: 42,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.surfaceElevated,
                    shape: BoxShape.circle,
                  ),
                ),
                if (isPng)
                  Positioned(
                    bottom: -2,
                    left: -2,
                    child: Image.asset(
                      kpi.assetPath,
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        kpi.isRevenue
                            ? Icons.account_balance_wallet_rounded
                            : Icons.roofing_rounded,
                        color: colors.brandPrimary,
                        size: 20,
                      ),
                    ),
                  )
                else
                  Center(
                    child: SvgPicture.asset(
                      kpi.assetPath,
                      width: 18,
                      height: 18,
                      fit: BoxFit.contain,
                      placeholderBuilder: (_) => Icon(
                        kpi.isRevenue
                            ? Icons.account_balance_wallet_rounded
                            : Icons.roofing_rounded,
                        color: colors.brandPrimary,
                        size: 18,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Title + Value
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  kpi.title,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    kpi.value,
                    style: textTheme.titleMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
