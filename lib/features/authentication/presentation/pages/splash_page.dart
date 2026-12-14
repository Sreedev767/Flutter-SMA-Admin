import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../application/auth_notifier.dart';
import '../../application/auth_state.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Color?> _emblemColorAnimation;
  bool _animationCompleted = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.15, 0.75, curve: Curves.easeOut),
      ),
    );

    // Matches Airbnb iOS Onboarding 01 -> 02 emblem color reveal (#EBEBEB -> #FF385C)
    _emblemColorAnimation = ColorTween(
      begin: const Color(0xFFEBEBEB),
      end: AppTheme.primaryColor,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 0.9, curve: Curves.easeInOut),
      ),
    );

    _controller.forward();

    // Ensure splash animation stays visible for at least 2 seconds before navigating
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        _animationCompleted = true;
        _checkAndNavigate();
      }
    });
  }

  void _checkAndNavigate() {
    if (_hasNavigated || !_animationCompleted || !mounted) return;

    final authState = ref.read(authNotifierProvider);

    if (authState.status == AuthStatus.checkingStorage ||
        authState.status == AuthStatus.checkingConnectivity ||
        authState.status == AuthStatus.checkingToken ||
        authState.status == AuthStatus.initial) {
      return;
    }

    _hasNavigated = true;

    if (authState.status == AuthStatus.authenticated) {
      context.go('/dashboard');
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      _checkAndNavigate();
    });

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBackground : Colors.white;
    final titleColor =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final subtitleColor =
        isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final emblemColor =
                  _emblemColorAnimation.value ?? AppTheme.primaryColor;
              return ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 84,
                      height: 84,
                      child: CustomPaint(
                        painter: _DormInSplashEmblemPainter(color: emblemColor),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'DormIn',
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: titleColor,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Owner · Staff · Occupant App',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: subtitleColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DormInSplashEmblemPainter extends CustomPainter {
  final Color color;

  const _DormInSplashEmblemPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Clean architectural roof/arch emblem inspired by Airbnb's Bélo stroke weight
    final outerPath = Path()
      ..moveTo(w * 0.50, h * 0.12)
      ..cubicTo(w * 0.34, h * 0.12, w * 0.14, h * 0.58, w * 0.16, h * 0.72)
      ..cubicTo(w * 0.18, h * 0.85, w * 0.34, h * 0.88, w * 0.50, h * 0.76)
      ..cubicTo(w * 0.66, h * 0.88, w * 0.82, h * 0.85, w * 0.84, h * 0.72)
      ..cubicTo(w * 0.86, h * 0.58, w * 0.66, h * 0.12, w * 0.50, h * 0.12)
      ..close();

    canvas.drawPath(outerPath, strokePaint);

    // Inner doorway arch
    final innerPath = Path()
      ..moveTo(w * 0.50, h * 0.44)
      ..cubicTo(w * 0.40, h * 0.44, w * 0.38, h * 0.60, w * 0.50, h * 0.74)
      ..cubicTo(w * 0.62, h * 0.60, w * 0.60, h * 0.44, w * 0.50, h * 0.44)
      ..close();

    canvas.drawPath(innerPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _DormInSplashEmblemPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
