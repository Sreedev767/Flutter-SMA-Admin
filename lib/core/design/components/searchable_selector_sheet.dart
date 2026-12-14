import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/design_theme_extension.dart';
import '../tokens/design_colors.dart';
import '../tokens/design_radii.dart';
import '../tokens/design_spacing.dart';
import 'app_feedback_states.dart';
import 'app_text_field.dart';
import 'bottom_sheet_scaffold.dart';
import 'status_chip.dart';

/// Canonical Searchable Selector Sheet for picking Rooms, Beds, Residents,
/// Staff, or Categories.
///
/// Built atop [BottomSheetScaffold] and [AppTextField] (with reactive clear
/// button) with live filtering, `>= 48dp` rows, optional [StatusChip] badge,
/// and [EmptyState] when no items match the query.
class SearchableSelectorSheet<T> extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String searchHint;
  final List<T> items;
  final T? selectedItem;
  final String Function(T item) labelBuilder;
  final String? Function(T item)? subtitleBuilder;
  final DormInStatus? Function(T item)? statusBuilder;
  final Widget? Function(T item)? leadingBuilder;
  final Widget? Function(T item)? trailingBuilder;
  final bool Function(T item, String query)? searchMatcher;
  final bool Function(T a, T b)? itemEquals;
  final ValueChanged<T> onSelected;
  final String emptyTitle;
  final String emptyMessage;

  const SearchableSelectorSheet({
    super.key,
    required this.title,
    required this.items,
    required this.labelBuilder,
    required this.onSelected,
    this.subtitle,
    this.searchHint = 'Search...',
    this.selectedItem,
    this.subtitleBuilder,
    this.statusBuilder,
    this.leadingBuilder,
    this.trailingBuilder,
    this.searchMatcher,
    this.itemEquals,
    this.emptyTitle = 'No Matches Found',
    this.emptyMessage = 'Try adjusting your search keywords.',
  });

  @override
  State<SearchableSelectorSheet<T>> createState() =>
      _SearchableSelectorSheetState<T>();
}

class _SearchableSelectorSheetState<T>
    extends State<SearchableSelectorSheet<T>> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _isSame(T a, T? b) {
    if (b == null) return false;
    if (widget.itemEquals != null) return widget.itemEquals!(a, b);
    return a == b;
  }

  List<T> get _filteredItems {
    final trimmed = _query.trim().toLowerCase();
    if (trimmed.isEmpty) return widget.items;
    return widget.items.where((item) {
      if (widget.searchMatcher != null) {
        return widget.searchMatcher!(item, trimmed);
      }
      final label = widget.labelBuilder(item).toLowerCase();
      final sub = (widget.subtitleBuilder?.call(item) ?? '').toLowerCase();
      return label.contains(trimmed) || sub.contains(trimmed);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final filtered = _filteredItems;

    return BottomSheetScaffold(
      title: widget.title,
      subtitle: widget.subtitle,
      scrollable: false,
      bodyPadding: const EdgeInsets.fromLTRB(
        DesignSpacing.s16,
        DesignSpacing.s12,
        DesignSpacing.s16,
        DesignSpacing.s16,
      ),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            key: const Key('selector_search_field'),
            controller: _searchCtrl,
            hintText: widget.searchHint,
            prefixIcon: CupertinoIcons.search,
            showClearButton: true,
            textInputAction: TextInputAction.search,
            onChanged: (v) => setState(() => _query = v),
            onCleared: () => setState(() => _query = ''),
          ),
          const SizedBox(height: DesignSpacing.s12),
          Flexible(
            child: filtered.isEmpty
                ? SingleChildScrollView(
                    child: EmptyState(
                      icon: CupertinoIcons.search,
                      title: widget.emptyTitle,
                      message: widget.emptyMessage,
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: DesignSpacing.s8),
                    itemBuilder: (ctx, index) {
                      final item = filtered[index];
                      final isSelected = _isSame(item, widget.selectedItem);
                      final label = widget.labelBuilder(item);
                      final sub = widget.subtitleBuilder?.call(item);
                      final status = widget.statusBuilder?.call(item);
                      final leading = widget.leadingBuilder?.call(item);
                      final trailing = widget.trailingBuilder?.call(item);

                      final shape = DesignRadii.tileShape(
                        side: BorderSide(
                          color: isSelected ? c.brandPrimary : c.divider,
                        ),
                      );

                      return Semantics(
                        button: true,
                        selected: isSelected,
                        label: sub != null && sub.isNotEmpty
                            ? '$label, $sub'
                            : label,
                        child: DecoratedBox(
                          decoration: DesignRadii.decoration(
                            color: isSelected
                                ? c.brandContainer
                                : c.surfaceSecondary,
                            radius: DesignRadii.tile,
                            borderColor: isSelected
                                ? c.brandPrimary
                                : c.divider,
                          ),
                          child: Material(
                            type: MaterialType.transparency,
                            shape: shape,
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              customBorder: shape,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                widget.onSelected(item);
                              },
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: DesignSpacing.minTouchTarget,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: DesignSpacing.s12,
                                    vertical: DesignSpacing.s12,
                                  ),
                                  child: Row(
                                    children: [
                                      if (leading != null) ...[
                                        leading,
                                        const SizedBox(
                                          width: DesignSpacing.s12,
                                        ),
                                      ],
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              label,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: t.bodyStrong.copyWith(
                                                color: isSelected
                                                    ? c.brandText
                                                    : c.textPrimary,
                                              ),
                                            ),
                                            if (sub != null &&
                                                sub.isNotEmpty) ...[
                                              const SizedBox(
                                                height: DesignSpacing.s4,
                                              ),
                                              Text(
                                                sub,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: t.caption.copyWith(
                                                  color: c.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      if (status != null) ...[
                                        const SizedBox(
                                          width: DesignSpacing.s8,
                                        ),
                                        StatusChip(
                                          status: status,
                                          compact: true,
                                        ),
                                      ],
                                      if (trailing != null) ...[
                                        const SizedBox(
                                          width: DesignSpacing.s8,
                                        ),
                                        trailing,
                                      ],
                                      if (isSelected) ...[
                                        const SizedBox(
                                          width: DesignSpacing.s8,
                                        ),
                                        Icon(
                                          CupertinoIcons.checkmark_circle_fill,
                                          size: 20,
                                          color: c.brandPrimary,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Opens [SearchableSelectorSheet] modally and returns the selected item (or
/// `null` if dismissed).
Future<T?> showSearchableSelectorSheet<T>({
  required BuildContext context,
  required String title,
  required List<T> items,
  required String Function(T item) labelBuilder,
  String? subtitle,
  String searchHint = 'Search...',
  T? selectedItem,
  String? Function(T item)? subtitleBuilder,
  DormInStatus? Function(T item)? statusBuilder,
  Widget? Function(T item)? leadingBuilder,
  Widget? Function(T item)? trailingBuilder,
  bool Function(T item, String query)? searchMatcher,
  bool Function(T a, T b)? itemEquals,
  String emptyTitle = 'No Matches Found',
  String emptyMessage = 'Try adjusting your search keywords.',
}) {
  final c = context.designColors;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: c.scrim,
    builder: (sheetCtx) => SearchableSelectorSheet<T>(
      title: title,
      subtitle: subtitle,
      searchHint: searchHint,
      items: items,
      selectedItem: selectedItem,
      labelBuilder: labelBuilder,
      subtitleBuilder: subtitleBuilder,
      statusBuilder: statusBuilder,
      leadingBuilder: leadingBuilder,
      trailingBuilder: trailingBuilder,
      searchMatcher: searchMatcher,
      itemEquals: itemEquals,
      emptyTitle: emptyTitle,
      emptyMessage: emptyMessage,
      onSelected: (picked) => Navigator.of(sheetCtx).pop(picked),
    ),
  );
}
