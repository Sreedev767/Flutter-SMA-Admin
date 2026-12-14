import 'package:equatable/equatable.dart';
import 'adaptive_enums.dart';
import 'page_definition.dart';

class ApplicationConfiguration extends Equatable {
  final Map<PageType, PageDefinition> pages;

  const ApplicationConfiguration({
    required this.pages,
  });

  PageDefinition? getPage(PageType pageType) => pages[pageType];

  @override
  List<Object?> get props => [pages];
}
