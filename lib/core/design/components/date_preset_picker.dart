import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/design_theme_extension.dart';
import '../tokens/design_radii.dart';
import '../tokens/design_spacing.dart';
import '../tokens/design_typography.dart';
import 'chip_selector.dart';

/// Quick date selection presets supported by [DatePresetPicker].
enum DatePreset { today, tomorrow, plusOneMonth, custom }

/// Canonical Date Picker with 1-tap `Today`, `Tomorrow`, `+1 Month`, and
/// `Custom` presets (plus live formatted date readout and Material date picker).
class DatePresetPicker extends StatelessWidget {
  final String? label;
  final DateTime selectedDate;
  final DateTime? referenceDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool enabled;
  final ValueChanged<DateTime>? onDateChanged;

  const DatePresetPicker({
    super.key,
    this.label,
    required this.selectedDate,
    this.referenceDate,
    this.firstDate,
    this.lastDate,
    this.enabled = true,
    this.onDateChanged,
  });

  static const _months = <String>[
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

  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Computes `base + 1 calendar month`, clamping day-of-month cleanly (e.g.
  /// Jan 31 -> Feb 28/29).
  static DateTime addOneMonth(DateTime base) {
    final targetYear = base.month == 12 ? base.year + 1 : base.year;
    final targetMonth = base.month == 12 ? 1 : base.month + 1;
    final lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final clampedDay = base.day > lastDayOfTargetMonth
        ? lastDayOfTargetMonth
        : base.day;
    return DateTime(targetYear, targetMonth, clampedDay);
  }

  static String formatDisplayDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    return '$d ${_months[date.month - 1]} ${date.year}';
  }

  DatePreset _resolveActivePreset(DateTime today) {
    final norm = _dateOnly(selectedDate);
    if (norm == today) return DatePreset.today;
    if (norm == today.add(const Duration(days: 1))) return DatePreset.tomorrow;
    if (norm == addOneMonth(today)) return DatePreset.plusOneMonth;
    return DatePreset.custom;
  }

  Future<void> _handlePresetTap(
    BuildContext context,
    DatePreset preset,
    DateTime today,
  ) async {
    if (!enabled || onDateChanged == null) return;
    switch (preset) {
      case DatePreset.today:
        onDateChanged!(today);
      case DatePreset.tomorrow:
        onDateChanged!(today.add(const Duration(days: 1)));
      case DatePreset.plusOneMonth:
        onDateChanged!(addOneMonth(today));
      case DatePreset.custom:
        final picked = await showDatePicker(
          context: context,
          initialDate: _dateOnly(selectedDate),
          firstDate: firstDate ?? DateTime(2020),
          lastDate: lastDate ?? DateTime(2100),
        );
        if (picked != null) {
          onDateChanged!(_dateOnly(picked));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final today = _dateOnly(referenceDate ?? DateTime.now());
    final activePreset = _resolveActivePreset(today);
    final formatted = formatDisplayDate(selectedDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (label != null && label!.isNotEmpty)
              Expanded(
                child: Text(
                  label!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.labelCompact.copyWith(color: c.textSecondary),
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: DesignSpacing.s12,
                vertical: DesignSpacing.s4,
              ),
              decoration: DesignRadii.decoration(
                color: c.surfaceSecondary,
                radius: DesignRadii.chip,
                borderColor: c.border,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.calendar,
                    size: 14,
                    color: c.brandText,
                  ),
                  const SizedBox(width: DesignSpacing.s4),
                  Text(
                    formatted,
                    key: const Key('date_preset_selected_label'),
                    style: t.labelCompact.copyWith(color: c.textPrimary).tabular,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: DesignSpacing.s8),
        ChipSelector<DatePreset>.single(
          enabled: enabled,
          selected: activePreset,
          options: const [
            ChipSelectorOption(value: DatePreset.today, label: 'Today'),
            ChipSelectorOption(value: DatePreset.tomorrow, label: 'Tomorrow'),
            ChipSelectorOption(
              value: DatePreset.plusOneMonth,
              label: '+1 Month',
            ),
            ChipSelectorOption(
              value: DatePreset.custom,
              label: 'Custom',
              icon: CupertinoIcons.calendar_today,
            ),
          ],
          onChanged: enabled && onDateChanged != null
              ? (preset) => _handlePresetTap(context, preset, today)
              : null,
        ),
      ],
    );
  }
}
