import 'package:flutter/widgets.dart';
import '../../domain/entities/adaptive_enums.dart';
import '../../domain/entities/section_definition.dart';
import '../../domain/entities/workspace_context.dart';

typedef SectionWidgetBuilder = Widget Function(
  BuildContext context,
  SectionDefinition section,
  WorkspaceContext workspaceContext,
);

class WidgetRegistry {
  final Map<WidgetType, SectionWidgetBuilder> _builders = {};

  void register(WidgetType widgetType, SectionWidgetBuilder builder) {
    _builders[widgetType] = builder;
  }

  Widget build(
    BuildContext context,
    WidgetType widgetType,
    SectionDefinition section,
    WorkspaceContext workspaceContext,
  ) {
    final builder = _builders[widgetType];
    if (builder == null) return const SizedBox.shrink();
    return builder(context, section, workspaceContext);
  }
}
