import 'package:flutter/material.dart';
import '../../../../core/design_system/components/inputs/app_search_bar.dart';

/// Legacy ReportSearchBar adapter delegating styling to AppSearchBar design system component.
class ReportSearchBar extends StatelessWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onFilterTap;

  const ReportSearchBar({
    super.key,
    this.hintText = 'Search reports...',
    required this.onChanged,
    this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppSearchBar(
      hintText: hintText,
      onChanged: onChanged,
      onFilterTap: onFilterTap,
    );
  }
}
