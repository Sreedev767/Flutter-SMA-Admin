import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/design/design.dart';

/// Column definition for [ReportDataView] on desktop/tablet viewports.
class ReportTableColumn<T> {
  final String title;
  final Widget Function(T item) cellBuilder;
  final bool isNumeric;

  const ReportTableColumn({
    required this.title,
    required this.cellBuilder,
    this.isNumeric = false,
  });
}

/// Canonical Responsive Report Data View (`< 720px`: card list, `>= 720px`:
/// horizontal-scroll-safe `DataTable` inside `AppCard`), supporting pagination
/// [ScrollController] and pull-to-refresh physics.
class ReportDataView<T> extends StatelessWidget {
  final List<ReportTableColumn<T>> columns;
  final List<T> items;
  final Widget Function(T item) mobileCardBuilder;
  final ScrollController? controller;
  final bool isLoadingMore;

  const ReportDataView({
    super.key,
    required this.columns,
    required this.items,
    required this.mobileCardBuilder,
    this.controller,
    this.isLoadingMore = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final width = MediaQuery.sizeOf(context).width;

    if (width < 720) {
      return ListView.separated(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: DesignSpacing.s4, bottom: 96),
        itemCount: items.length + (isLoadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: DesignSpacing.s12),
        itemBuilder: (context, index) {
          if (index >= items.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: DesignSpacing.s12),
                child: CupertinoActivityIndicator(),
              ),
            );
          }
          return MaxWidthContainer.data(child: mobileCardBuilder(items[index]));
        },
      );
    }

    return SingleChildScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: DesignSpacing.s8, bottom: 96),
      child: MaxWidthContainer.data(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              padding: EdgeInsets.zero,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 680),
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      c.surfaceSecondary,
                    ),
                    dataRowColor: WidgetStateProperty.all(c.surface),
                    dividerThickness: 1,
                    headingTextStyle: t.labelCompact.copyWith(
                      color: c.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                    dataTextStyle: t.body.copyWith(color: c.textPrimary),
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
                                .map((col) => DataCell(col.cellBuilder(item)))
                                .toList(),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
            if (isLoadingMore)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: DesignSpacing.s16),
                child: Center(child: CupertinoActivityIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
