import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design_system/design_system.dart';
import '../../application/residents_state.dart';
import '../../infrastructure/dtos/resident_dtos.dart';

Future<bool?> showLeaveManagementSheet({
  required BuildContext context,
  required int propertyId,
  required ResidentItemDto resident,
  required Future<ResidentActionOutcome> Function(LeaveRequestPayload)
  onCreateLeave,
  required Future<ResidentActionOutcome> Function({
    required int propertyId,
    required int occupantId,
    int? leaveId,
  })
  onMarkReturn,
}) {
  if (resident.isOnLeave) {
    return showIosG2BottomSheet<bool>(
      context: context,
      title: 'Mark Resident Returned',
      subtitle: '${resident.fullName} · ${resident.unitLabel}',
      builder: (sheetCtx) => _MarkReturnContent(
        propertyId: propertyId,
        resident: resident,
        onMarkReturn: onMarkReturn,
      ),
    );
  }

  return showIosG2BottomSheet<bool>(
    context: context,
    title: 'Record Resident Leave',
    subtitle: '${resident.fullName} · ${resident.unitLabel}',
    builder: (sheetCtx) => _CreateLeaveForm(
      propertyId: propertyId,
      resident: resident,
      onCreateLeave: onCreateLeave,
    ),
  );
}

class _MarkReturnContent extends StatefulWidget {
  final int propertyId;
  final ResidentItemDto resident;
  final Future<ResidentActionOutcome> Function({
    required int propertyId,
    required int occupantId,
    int? leaveId,
  })
  onMarkReturn;

  const _MarkReturnContent({
    required this.propertyId,
    required this.resident,
    required this.onMarkReturn,
  });

  @override
  State<_MarkReturnContent> createState() => _MarkReturnContentState();
}

class _MarkReturnContentState extends State<_MarkReturnContent> {
  bool _submitting = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final leave = widget.resident.activeLeave;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (leave != null) ...[
          IosG2Card(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Leave Period: ${leave.formattedDateRange}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (leave.reason.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Reason: ${leave.reason}',
                    style: TextStyle(fontSize: 13, color: secondaryText),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (_error != null) ...[
          Text(
            _error!,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.appleRed,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
        ],
        IosG2Button(
          label: 'Confirm Return to Hostel',
          leadingIcon: CupertinoIcons.checkmark_circle_fill,
          isLoading: _submitting,
          onPressed: _submitting
              ? null
              : () async {
                  setState(() {
                    _submitting = true;
                    _error = null;
                  });
                  final outcome = await widget.onMarkReturn(
                    propertyId: widget.propertyId,
                    occupantId: widget.resident.occupantId,
                    leaveId: leave?.leaveId,
                  );
                  if (!context.mounted) return;
                  if (outcome.isSuccess) {
                    Navigator.of(context).pop(true);
                  } else {
                    setState(() {
                      _submitting = false;
                      _error = outcome.errorMessage;
                    });
                  }
                },
        ),
      ],
    );
  }
}

class _CreateLeaveForm extends StatefulWidget {
  final int propertyId;
  final ResidentItemDto resident;
  final Future<ResidentActionOutcome> Function(LeaveRequestPayload)
  onCreateLeave;

  const _CreateLeaveForm({
    required this.propertyId,
    required this.resident,
    required this.onCreateLeave,
  });

  @override
  State<_CreateLeaveForm> createState() => _CreateLeaveFormState();
}

class _CreateLeaveFormState extends State<_CreateLeaveForm> {
  DateTime _fromDate = DateTime.now();
  DateTime _toDate = DateTime.now().add(const Duration(days: 3));
  final _reasonController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isFrom}) async {
    HapticFeedback.selectionClick();
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (popupCtx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          height: 260,
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.of(popupCtx).pop(),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        color: AppColors.brandRose,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: isFrom ? _fromDate : _toDate,
                  onDateTimeChanged: (dt) {
                    setState(() {
                      if (isFrom) {
                        _fromDate = dt;
                        if (_toDate.isBefore(_fromDate)) {
                          _toDate = _fromDate.add(const Duration(days: 1));
                        }
                      } else {
                        _toDate = dt;
                      }
                    });
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _pickDate(isFrom: true),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: AppShapes.decoration(
                    color: isDark
                        ? AppColors.darkElevatedSurface
                        : AppColors.lightBackground,
                    radius: 12,
                    borderColor: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'From Date',
                        style: TextStyle(fontSize: 11, color: secondaryText),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatResidentDateOnly(_fromDate.toIso8601String()),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: primaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => _pickDate(isFrom: false),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: AppShapes.decoration(
                    color: isDark
                        ? AppColors.darkElevatedSurface
                        : AppColors.lightBackground,
                    radius: 12,
                    borderColor: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Expected Return',
                        style: TextStyle(fontSize: 11, color: secondaryText),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatResidentDateOnly(_toDate.toIso8601String()),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: primaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        IosG2TextField(
          controller: _reasonController,
          label: 'Leave Reason *',
          hintText: 'e.g. Going home for festival',
          prefixIcon: CupertinoIcons.doc_text,
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.appleRed,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 16),
        IosG2Button(
          label: 'Save Leave Request',
          leadingIcon: CupertinoIcons.calendar_badge_minus,
          isLoading: _submitting,
          onPressed: _submitting
              ? null
              : () async {
                  if (_reasonController.text.trim().length < 2) {
                    setState(() => _error = 'Please enter a leave reason.');
                    return;
                  }
                  if (_toDate.isBefore(_fromDate)) {
                    setState(
                      () => _error = 'Return date must be after start date.',
                    );
                    return;
                  }
                  setState(() {
                    _submitting = true;
                    _error = null;
                  });
                  final outcome = await widget.onCreateLeave(
                    LeaveRequestPayload(
                      propertyId: widget.propertyId,
                      occupantId: widget.resident.occupantId,
                      fromDate: _fromDate,
                      toDate: _toDate,
                      reason: _reasonController.text.trim(),
                    ),
                  );
                  if (!context.mounted) return;
                  if (outcome.isSuccess) {
                    Navigator.of(context).pop(true);
                  } else {
                    setState(() {
                      _submitting = false;
                      _error = outcome.errorMessage;
                    });
                  }
                },
        ),
      ],
    );
  }
}
