import 'package:equatable/equatable.dart';
import 'adaptive_enums.dart';
import 'visibility_definition.dart';

class SectionDefinition extends Equatable {
  final SectionType sectionType;
  final WidgetType widgetTypeKey;
  final String title;
  final int priority;
  final VisibilityDefinition visibility;
  final Map<String, dynamic> params;

  const SectionDefinition({
    required this.sectionType,
    required this.widgetTypeKey,
    required this.title,
    required this.priority,
    this.visibility = const VisibilityDefinition.alwaysVisible(),
    this.params = const {},
  });

  @override
  List<Object?> get props => [
        sectionType,
        widgetTypeKey,
        title,
        priority,
        visibility,
        params,
      ];
}
