import 'package:flutter/widgets.dart';
import '../../../../../core/adaptive/domain/entities/section_definition.dart';
import '../../../../../core/adaptive/domain/entities/workspace_context.dart';
import '../../../../../core/adaptive/infrastructure/registries/widget_registry.dart';

class AdaptiveSectionRenderer extends StatelessWidget {
  final List<SectionDefinition> sections;
  final WorkspaceContext workspaceContext;
  final WidgetRegistry widgetRegistry;

  const AdaptiveSectionRenderer({
    super.key,
    required this.sections,
    required this.workspaceContext,
    required this.widgetRegistry,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sections.map((section) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 24.0),
          child: widgetRegistry.build(
            context,
            section.widgetTypeKey,
            section,
            workspaceContext,
          ),
        );
      }).toList(),
    );
  }
}
