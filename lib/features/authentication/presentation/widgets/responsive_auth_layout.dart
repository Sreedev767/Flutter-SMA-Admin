import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';

/// Apple HIG Dual-Theme Auth Layout (Light #F2F2F7 / OLED Dark #000000).
/// Features a subtle top ambient iOS gradient accent fading cleanly into
/// the solid canvas, zero glassmorphism, and an optional `IosMinimalAppBar`
/// with a single minimal `CupertinoIcons.chevron_back` back button.
class ResponsiveAuthLayout extends StatelessWidget {
  final Widget child;
  final Widget? header;
  final String? appBarTitle;
  final bool showBackButton;
  final VoidCallback? onBack;
  final bool showTopAmbientGradient;

  const ResponsiveAuthLayout({
    super.key,
    required this.child,
    this.header,
    this.appBarTitle,
    this.showBackButton = true,
    this.onBack,
    this.showTopAmbientGradient = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvasColor = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    final VoidCallback resolvedBack =
        onBack ??
        () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/login');
          }
        };

    return Scaffold(
      backgroundColor: canvasColor,
      appBar: (showBackButton || (appBarTitle != null && appBarTitle!.isNotEmpty))
          ? IosMinimalAppBar(
              title: appBarTitle ?? '',
              showBackButton: showBackButton,
              onBack: resolvedBack,
              showBottomBorder: false,
              backgroundColor: Colors.transparent,
            )
          : null,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          if (showTopAmbientGradient)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 220,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.brandRose.withValues(
                          alpha: isDark ? 0.16 : 0.09,
                        ),
                        AppColors.brandRoseGradientEnd.withValues(
                          alpha: isDark ? 0.05 : 0.03,
                        ),
                        canvasColor.withValues(alpha: 0.0),
                      ],
                      stops: const [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 680;
                return Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 24 : 0,
                      vertical: isWide ? 24 : 8,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (header != null) ...[
                            header!,
                            const SizedBox(height: 16),
                          ],
                          child,
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
