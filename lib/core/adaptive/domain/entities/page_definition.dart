import 'package:equatable/equatable.dart';
import 'adaptive_enums.dart';
import 'section_definition.dart';
import 'visibility_definition.dart';

class PageDefinition extends Equatable {
  final PageType pageType;
  final String title;
  final VisibilityDefinition visibility;
  final List<SectionDefinition> sections;

  const PageDefinition({
    required this.pageType,
    required this.title,
    this.visibility = const VisibilityDefinition.alwaysVisible(),
    required this.sections,
  });

  @override
  List<Object?> get props => [pageType, title, visibility, sections];
}
