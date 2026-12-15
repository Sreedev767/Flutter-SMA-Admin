import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/design/design.dart';

/// Canonical Search Bar for Report screens powered by [AppTextField]
/// (working reactive clear button, dark-mode safe, >= 48dp filter trigger).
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
    final c = context.designColors;
    return Row(
      children: [
        Expanded(
          child: AppTextField(
            hintText: hintText,
            prefixIcon: CupertinoIcons.search,
            showClearButton: true,
            onChanged: onChanged,
            onCleared: () => onChanged(''),
          ),
        ),
        if (onFilterTap != null) ...[
          const SizedBox(width: DesignSpacing.s8),
          Semantics(
            button: true,
            label: 'Filter date range',
            child: DecoratedBox(
              decoration: DesignRadii.decoration(
                color: c.surface,
                radius: DesignRadii.tile,
                borderColor: c.border,
              ),
              child: IconButton(
                tooltip: 'Filter dates',
                constraints: const BoxConstraints(
                  minWidth: DesignSpacing.minTouchTarget,
                  minHeight: DesignSpacing.minTouchTarget,
                ),
                onPressed: onFilterTap,
                icon: Icon(
                  CupertinoIcons.slider_horizontal_3,
                  size: 20,
                  color: c.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
