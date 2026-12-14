import 'package:flutter/material.dart';
import '../foundation/breakpoints/breakpoints.dart';

typedef ResponsiveLayoutBuilder = Widget Function(BuildContext context, WindowClass windowClass);

/// Responsive Layout Builder Widget based on screen width breakpoints.
class ResponsiveBuilder extends StatelessWidget {
  final ResponsiveLayoutBuilder builder;

  const ResponsiveBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final WindowClass windowClass;

        if (width < AppBreakpoints.compact) {
          windowClass = WindowClass.compact;
        } else if (width < AppBreakpoints.medium) {
          windowClass = WindowClass.medium;
        } else if (width < AppBreakpoints.expanded) {
          windowClass = WindowClass.expanded;
        } else {
          windowClass = WindowClass.ultraWide;
        }

        return builder(context, windowClass);
      },
    );
  }
}
