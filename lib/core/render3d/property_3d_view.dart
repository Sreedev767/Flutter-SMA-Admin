import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'mesh3d.dart';
import 'scene3d_painter.dart';

/// Smooth, slow, continuous 360-degree turntable 3D architectural viewer.
///
/// Renders [Model3D] directly on Flutter's Canvas at 60fps across Web, Android,
/// and iOS with zero WebView/WebGL seams. Auto-rotates slowly 360° from
/// [Model3D.homeYaw], allows effortless horizontal drag-to-orbit, and
/// seamlessly resumes slow 360° spinning from the new angle when released.
class Property3DView extends StatefulWidget {
  final Model3D model;
  final double height;
  final Duration rotationPeriod;
  final VoidCallback? onTap;
  final bool autoRotate;

  const Property3DView({
    super.key,
    required this.model,
    this.height = 176,
    this.rotationPeriod = const Duration(seconds: 26),
    this.onTap,
    this.autoRotate = true,
  });

  @override
  State<Property3DView> createState() => _Property3DViewState();
}

class _Property3DViewState extends State<Property3DView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;
  late double _baseYaw;
  double _lastTickValue = 0.0;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _baseYaw = widget.model.homeYaw;
    _spinController = AnimationController(
      vsync: this,
      duration: widget.rotationPeriod,
    )..addListener(_onSpinTick);

    if (widget.autoRotate) {
      _spinController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant Property3DView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.model.name != widget.model.name) {
      _baseYaw = widget.model.homeYaw;
    }
    if (oldWidget.rotationPeriod != widget.rotationPeriod) {
      _spinController.duration = widget.rotationPeriod;
      if (widget.autoRotate && !_spinController.isAnimating) {
        _spinController.repeat();
      }
    }
    if (oldWidget.autoRotate != widget.autoRotate) {
      if (widget.autoRotate) {
        _lastTickValue = _spinController.value;
        _spinController.repeat();
      } else {
        _spinController.stop();
      }
    }
  }

  void _onSpinTick() {
    final current = _spinController.value;
    var delta = current - _lastTickValue;
    if (delta < 0) delta += 1.0; // wrapped around 1.0 -> 0.0
    _lastTickValue = current;
    if (!_isDragging && widget.autoRotate) {
      // Gentle, slow continuous 360-degree turntable spin
      _baseYaw = (_baseYaw + delta * math.pi * 2) % (math.pi * 2);
    }
  }

  @override
  void dispose() {
    _spinController
      ..removeListener(_onSpinTick)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap == null
          ? null
          : () {
              HapticFeedback.lightImpact();
              widget.onTap?.call();
            },
      onHorizontalDragStart: (_) {
        _isDragging = true;
      },
      onHorizontalDragUpdate: (details) {
        setState(() {
          _baseYaw = (_baseYaw - details.delta.dx * 0.013) % (math.pi * 2);
        });
      },
      onHorizontalDragEnd: (_) {
        _isDragging = false;
      },
      onHorizontalDragCancel: () {
        _isDragging = false;
      },
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _spinController,
            builder: (context, _) {
              return CustomPaint(
                painter: _FlutterScene3DPainter(
                  Scene3DPainter(
                    model: widget.model,
                    yaw: _baseYaw,
                    isDark: isDark,
                  ),
                ),
                size: Size.infinite,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FlutterScene3DPainter extends CustomPainter {
  final Scene3DPainter _delegate;

  const _FlutterScene3DPainter(this._delegate);

  @override
  void paint(Canvas canvas, Size size) => _delegate.paint(canvas, size);

  @override
  bool shouldRepaint(covariant _FlutterScene3DPainter oldDelegate) =>
      _delegate.shouldRepaint(oldDelegate._delegate);
}
