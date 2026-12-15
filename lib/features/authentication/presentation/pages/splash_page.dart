import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../application/auth_notifier.dart';
import '../../application/auth_state.dart';

class SplashPage extends ConsumerStatefulWidget {
  /// Short minimum reveal so the emblem does not flash for 1 frame (`P0-2`:
  /// replaces the legacy 2,000ms artificial startup delay).
  static const Duration kMinRevealDuration = Duration(milliseconds: 300);

  /// Threshold after which Splash displays a helpful cold-start wake-up hint
  /// if auth token refresh is waiting on a sleeping Render server.
  static const Duration kServerWakeupDelay = Duration(seconds: 5);

  final Duration minRevealDuration;
  final Duration serverWakeupDelay;

  const SplashPage({
    super.key,
    this.minRevealDuration = kMinRevealDuration,
    this.serverWakeupDelay = kServerWakeupDelay,
  });

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Color?> _emblemColorAnimation;
  Timer? _minRevealTimer;
  Timer? _wakeupTimer;
  bool _minRevealCompleted = false;
  bool _showServerWakingHint = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );

    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.85, curve: Curves.easeOut),
      ),
    );

    // Matches Airbnb iOS Onboarding 01 -> 02 emblem color reveal (#EBEBEB -> #FF385C)
    _emblemColorAnimation = ColorTween(
      begin: const Color(0xFFEBEBEB),
      end: AppTheme.primaryColor,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.15, 0.95, curve: Curves.easeInOut),
      ),
    );

    _controller.forward();

    // P0-2: Navigate as soon as auth resolves (after <= 300ms emblem reveal).
    _minRevealTimer = Timer(widget.minRevealDuration, () {
      if (!mounted) return;
      _minRevealCompleted = true;
      _checkAndNavigate();
    });

    _wakeupTimer = Timer(widget.serverWakeupDelay, () {
      if (!mounted || _hasNavigated) return;
      setState(() => _showServerWakingHint = true);
    });
  }

  void _checkAndNavigate() {
    if (_hasNavigated || !_minRevealCompleted || !mounted) return;

    final authState = ref.read(authNotifierProvider);

    if (authState.status == AuthStatus.checkingStorage ||
        authState.status == AuthStatus.checkingConnectivity ||
        authState.status == AuthStatus.checkingToken ||
        authState.status == AuthStatus.initial) {
      return;
    }

    _hasNavigated = true;
    _wakeupTimer?.cancel();

    final router = GoRouter.maybeOf(context);
    if (router == null) return;

    if (authState.status == AuthStatus.authenticated) {
      router.go('/dashboard');
    } else if (authState.status == AuthStatus.awaitingBiometric) {
      router.go('/login');
    } else if (authState.status == AuthStatus.sessionLocked) {
      router.go('/lock');
    } else {
      router.go('/login');
    }
  }

  @override
  void dispose() {
    _minRevealTimer?.cancel();
    _wakeupTimer?.cancel();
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
                          if (_showServerWakingHint) ...[
                            const SizedBox(height: 20),
                            Text(
                              'Server is waking up…',
                              key: const Key('splash_server_waking_text'),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: subtitleColor,
                              ),
                            ),
                          ],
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
