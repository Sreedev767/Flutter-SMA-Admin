import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design/design.dart';
import '../../domain/filters/report_filter.dart';

class DateRangePickerBottomSheet extends StatefulWidget {
  final ReportFilter initialFilter;
  final Function(DateTime? from, DateTime? to, DateRangePreset preset)
  onConfirm;

  const DateRangePickerBottomSheet({
    super.key,
    required this.initialFilter,
    required this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required ReportFilter initialFilter,
    required Function(DateTime? from, DateTime? to, DateRangePreset preset)
    onConfirm,
  }) {
    return showDesignBottomSheet<void>(
      context: context,
      title: 'Select date range',
      subtitle: 'Choose start and end dates not more than 366 days apart',
      bodyBuilder: (_) => DateRangePickerBottomSheet(
        initialFilter: initialFilter,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  State<DateRangePickerBottomSheet> createState() =>
      _DateRangePickerBottomSheetState();
}

class _DateRangePickerBottomSheetState
    extends State<DateRangePickerBottomSheet> {
  late DateRangePreset _selectedPreset;
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    _selectedPreset = widget.initialFilter.preset;
    _fromDate = widget.initialFilter.fromDate;
    _toDate = widget.initialFilter.toDate;

    if (_fromDate == null &&
        _toDate == null &&
        _selectedPreset == DateRangePreset.currentMonth) {
      _applyPresetDates(DateRangePreset.currentMonth);
    }
  }

  void _applyPresetDates(DateRangePreset preset) {
    final now = DateTime.now();
    switch (preset) {
      case DateRangePreset.today:
        _fromDate = DateTime(now.year, now.month, now.day);
        _toDate = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;
      case DateRangePreset.yesterday:
        final yesterday = now.subtract(const Duration(days: 1));
        _fromDate = DateTime(yesterday.year, yesterday.month, yesterday.day);
        _toDate = DateTime(
          yesterday.year,
          yesterday.month,
          yesterday.day,
          23,
          59,
          59,
        );
        break;
      case DateRangePreset.currentWeek:
        final monday = now.subtract(Duration(days: now.weekday - 1));
        _fromDate = DateTime(monday.year, monday.month, monday.day);
        _toDate = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;
      case DateRangePreset.currentMonth:
        _fromDate = DateTime(now.year, now.month, 1);
        _toDate = DateTime(now.year, now.month, now.day);
        break;
      case DateRangePreset.lastMonth:
        final firstOfCurrentMonth = DateTime(now.year, now.month, 1);
        final lastMonthEnd = firstOfCurrentMonth.subtract(
          const Duration(days: 1),
        );
        _fromDate = DateTime(lastMonthEnd.year, lastMonthEnd.month, 1);
        _toDate = lastMonthEnd;
        break;
      case DateRangePreset.last3Months:
        _fromDate = DateTime(now.year, now.month - 3, 1);
        _toDate = DateTime(now.year, now.month, now.day);
        break;
      case DateRangePreset.lastFinancialYear:
        final currentYear = now.month >= 4 ? now.year : now.year - 1;
        _fromDate = DateTime(currentYear - 1, 4, 1);
        _toDate = DateTime(currentYear, 3, 31);
        break;
      case DateRangePreset.custom:
        break;
    }
  }

  String _formatDisplayDate(DateTime? dt) {
    if (dt == null) return 'DD/MM/YY';
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final year = dt.year.toString().substring(2);
    return '$day/$month/$year';
  }

  String _getPresetSubtitle(DateRangePreset preset) {
    final now = DateTime.now();
    switch (preset) {
      case DateRangePreset.currentMonth:
        return '01 ${_getMonthAbbr(now.month)} - ${now.day} ${_getMonthAbbr(now.month)} ${now.year}';
      case DateRangePreset.last3Months:
        final start = DateTime(now.year, now.month - 3, 1);
        return '01 ${_getMonthAbbr(start.month)} - ${_getMonthAbbr(now.month)} ${now.year}';
      case DateRangePreset.lastFinancialYear:
        final currentFY = now.month >= 4 ? now.year : now.year - 1;
        return 'Apr ${currentFY - 1} - Mar $currentFY';
      default:
        return '';
    }
  }

  String _getMonthAbbr(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  Future<void> _selectDate(bool isFrom) async {
    final c = context.designColors;
    final picked = await showDatePicker(
      context: context,
      useRootNavigator: true,
      initialDate: (isFrom ? _fromDate : _toDate) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: c.isDark
                ? ColorScheme.dark(
                    primary: c.brandPrimary,
                    onPrimary: c.onBrand,
                    surface: c.surface,
                    onSurface: c.textPrimary,
                  )
                : ColorScheme.light(
                    primary: c.brandPrimary,
                    onPrimary: c.onBrand,
                    surface: c.surface,
                    onSurface: c.textPrimary,
                  ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedPreset = DateRangePreset.custom;
        if (isFrom) {
          _fromDate = picked;
        } else {
          _toDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildPresetRadioTile(DateRangePreset.currentMonth, 'Current month'),
        _buildPresetRadioTile(DateRangePreset.last3Months, 'Last 3 months'),
        _buildPresetRadioTile(
          DateRangePreset.lastFinancialYear,
          'Last financial year',
        ),
        _buildPresetRadioTile(DateRangePreset.custom, 'Custom'),
        const SizedBox(height: DesignSpacing.s16),
        Row(
          children: [
            Expanded(
              child: _buildDateField(
                'From',
                _fromDate,
                () => _selectDate(true),
              ),
            ),
            const SizedBox(width: DesignSpacing.s12),
            Expanded(
              child: _buildDateField('To', _toDate, () => _selectDate(false)),
            ),
          ],
        ),
        const SizedBox(height: DesignSpacing.s20),
        AppButton(
          label: 'Confirm',
          leadingIcon: CupertinoIcons.checkmark_circle_fill,
          expand: true,
          onPressed: () {
            if (_selectedPreset != DateRangePreset.custom) {
              _applyPresetDates(_selectedPreset);
            }
            widget.onConfirm(_fromDate, _toDate, _selectedPreset);
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }

  Widget _buildPresetRadioTile(DateRangePreset preset, String title) {
    final c = context.designColors;
    final t = context.designText;
    final isSelected = _selectedPreset == preset;
    final subtitle = _getPresetSubtitle(preset);

    return Semantics(
      button: true,
      selected: isSelected,
      label: title,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            _selectedPreset = preset;
            if (preset != DateRangePreset.custom) {
              _applyPresetDates(preset);
            }
          });
        },
        borderRadius: DesignRadii.chipBorderRadius,
        hoverColor: c.interactiveHover,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: DesignSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: DesignSpacing.s8,
              horizontal: DesignSpacing.s4,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: (isSelected ? t.bodyStrong : t.body).copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: t.caption
                              .copyWith(color: c.textSecondary)
                              .tabular,
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  isSelected
                      ? CupertinoIcons.checkmark_circle_fill
                      : CupertinoIcons.circle,
                  size: 22,
                  color: isSelected ? c.brandPrimary : c.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateField(String label, DateTime? date, VoidCallback onTap) {
    final c = context.designColors;
    final t = context.designText;
    final shape = DesignRadii.tileShape(
      side: BorderSide(color: c.border, width: 1),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: t.labelCompact.copyWith(color: c.textSecondary)),
        const SizedBox(height: DesignSpacing.s4),
        Semantics(
          button: true,
          label: '$label date: ${_formatDisplayDate(date)}',
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: c.surfaceSecondary,
              shape: shape,
            ),
            child: Material(
              type: MaterialType.transparency,
              shape: shape,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                customBorder: shape,
                hoverColor: c.interactiveHover,
                onTap: onTap,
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDisplayDate(date),
                          style: t.bodyStrong
                              .copyWith(
                                color: date != null
                                    ? c.textPrimary
                                    : c.textSecondary,
                              )
                              .tabular,
                        ),
                        Icon(
                          CupertinoIcons.calendar,
                          color: c.brandText,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
