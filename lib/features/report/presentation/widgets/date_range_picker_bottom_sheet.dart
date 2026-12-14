import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design_system/components/ios_g2_bottom_sheet.dart';
import '../../../../core/design_system/components/ios_g2_button.dart';
import '../../../../core/design_system/foundation/colors/app_colors.dart';
import '../../../../core/design_system/foundation/shapes/app_shapes.dart';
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
    return showIosG2BottomSheet<void>(
      context: context,
      title: 'Select date range',
      subtitle: 'Choose start and end dates not more than 366 days apart',
      builder: (_) => DateRangePickerBottomSheet(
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final picked = await showDatePicker(
      context: context,
      useRootNavigator: true,
      initialDate: (isFrom ? _fromDate : _toDate) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? const ColorScheme.dark(
                    primary: AppColors.brandRose,
                    onPrimary: Colors.white,
                    surface: AppColors.darkSurface,
                    onSurface: AppColors.darkTextPrimary,
                  )
                : const ColorScheme.light(
                    primary: AppColors.brandRose,
                    onPrimary: Colors.white,
                    surface: AppColors.lightSurface,
                    onSurface: AppColors.lightTextPrimary,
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
    return SingleChildScrollView(
      child: Column(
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
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildDateField(
                  'From',
                  _fromDate,
                  () => _selectDate(true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDateField('To', _toDate, () => _selectDate(false)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          IosG2Button(
            label: 'Confirm',
            leadingIcon: CupertinoIcons.checkmark_circle_fill,
            onPressed: () {
              HapticFeedback.lightImpact();
              if (_selectedPreset != DateRangePreset.custom) {
                _applyPresetDates(_selectedPreset);
              }
              widget.onConfirm(_fromDate, _toDate, _selectedPreset);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPresetRadioTile(DateRangePreset preset, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final isSelected = _selectedPreset == preset;
    final subtitle = _getPresetSubtitle(preset);

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _selectedPreset = preset;
          if (preset != DateRangePreset.custom) {
            _applyPresetDates(preset);
          }
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 15,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(color: textSecondary, fontSize: 12),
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
              color: isSelected
                  ? AppColors.brandRose
                  : textSecondary.withValues(alpha: 0.55),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateField(String label, DateTime? date, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final fieldBg = isDark
        ? AppColors.darkElevatedSurface
        : AppColors.lightBackground;
    final borderColor = isDark
        ? AppColors.darkSeparator
        : AppColors.lightGroupedSeparator;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: textSecondary,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: ShapeDecoration(
              color: fieldBg,
              shape: SmoothRectangleBorder(
                borderRadius: AppShapes.smoothRadius(14),
                side: BorderSide(color: borderColor),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDisplayDate(date),
                  style: TextStyle(
                    color: date != null ? textPrimary : textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Icon(
                  CupertinoIcons.calendar,
                  color: AppColors.brandRose,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
