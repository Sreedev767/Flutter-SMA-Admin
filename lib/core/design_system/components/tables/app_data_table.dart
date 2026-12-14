import 'package:flutter/material.dart';
import '../../foundation/breakpoints/breakpoints.dart';
import '../../foundation/radius/radius_tokens.dart';
import '../../responsive/responsive_builder.dart';
import '../../theme/app_theme_extension.dart';

class DataTableColumn<T> {
  final String title;
  final Widget Function(T item) cellBuilder;
  final bool isNumeric;

  const DataTableColumn({
    required this.title,
    required this.cellBuilder,
    this.isNumeric = false,
  });
}

/// Universal Responsive Enterprise AppDataTable Component.
class AppDataTable<T> extends StatelessWidget {
  final List<DataTableColumn<T>> columns;
  final List<T> items;
  final Widget Function(T item) mobileCardBuilder;
  final bool isLoading;

  const AppDataTable({
    super.key,
    required this.columns,
    required this.items,
    required this.mobileCardBuilder,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;

    return ResponsiveBuilder(
      builder: (context, windowClass) {
        if (windowClass == WindowClass.compact) {
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => mobileCardBuilder(items[index]),
          );
        }

        // Desktop / Tablet Table View
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppRadius.borderLg,
              border: Border.all(color: colors.border),
            ),
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(colors.surfaceContainer),
              dataRowColor: WidgetStateProperty.all(colors.surface),
              headingTextStyle: textTheme.labelMedium?.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.bold,
              ),
              dataTextStyle: textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
              columns: columns
                  .map(
                    (col) => DataColumn(
                      label: Text(col.title),
                      numeric: col.isNumeric,
                    ),
                  )
                  .toList(),
              rows: items
                  .map(
                    (item) => DataRow(
                      cells: columns
                          .map(
                            (col) => DataCell(col.cellBuilder(item)),
                          )
                          .toList(),
                    ),
                  )
                  .toList(),
            ),
          ),
        );
      },
    );
  }
}
