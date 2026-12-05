import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../domain/entities/resolution.dart';
import '../../domain/entities/resolution_schedule.dart';
import '../../domain/usecases/create_or_save_draft.dart';
import '../../domain/usecases/edit_resolution.dart';
import '../providers/resolution_detail_provider.dart';
import '../utils/resolution_display_helpers.dart';
import 'edit_resolution_schedule_section.dart';
import 'edit_resolution_timeframe_target.dart';

/// Opens a Stitch-aligned modal bottom sheet (`Configure Goal` / `Edit Goal`)
/// wired to all supported [EditResolutionCommand] fields.
Future<EditResolutionCommand?> showEditResolutionSheet(
  BuildContext context, {
  required ResolutionDetailViewData data,
}) {
  return showModalBottomSheet<EditResolutionCommand>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _EditResolutionSheet(data: data),
  );
}

class _EditResolutionSheet extends StatefulWidget {
  const _EditResolutionSheet({required this.data});

  final ResolutionDetailViewData data;

  @override
  State<_EditResolutionSheet> createState() => _EditResolutionSheetState();
}

class _EditResolutionSheetState extends State<_EditResolutionSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _motivationController;
  late final TextEditingController _targetValueController;
  late final TextEditingController _targetUnitController;
  late final TextEditingController _durationController;

  late ResolutionCategory _category;
  late ResolutionPriority _priority;
  LocalDate? _startDate;
  LocalDate? _endDate;
  late bool _isOngoing;
  late bool _hasTarget;
  late bool _editSchedule;
  late RecurrenceType _recurrenceType;
  late int _selectedDaysMask;
  late int _weeklyTargetCount;
  late int _intervalDays;
  late bool _remindersEnabled;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final r = widget.data.resolution;
    final s = widget.data.currentSchedule;
    _titleController = TextEditingController(text: r.title);
    _descController = TextEditingController(text: r.description ?? '');
    _motivationController = TextEditingController(text: r.motivation ?? '');
    _targetValueController = TextEditingController(
      text: r.targetValue == null
          ? ''
          : ResolutionDisplayHelpers.formatNumber(r.targetValue!),
    );
    _targetUnitController = TextEditingController(text: r.targetUnit ?? '');
    _durationController = TextEditingController(
      text: s?.expectedDurationMinutes?.toString() ?? '',
    );

    _category = r.category ?? ResolutionCategory.personalDevelopment;
    _priority = r.priority;
    _startDate = r.startDate;
    _endDate = r.endDate;
    _isOngoing = r.endDate == null;
    _hasTarget = r.targetValue != null;
    _editSchedule = false;
    _recurrenceType = s?.recurrenceType ?? RecurrenceType.daily;
    _selectedDaysMask = s?.selectedDaysMask ?? ResolutionSchedule.allDaysMask;
    _weeklyTargetCount = s?.weeklyTargetCount ?? 3;
    _intervalDays = s?.intervalDays ?? 2;
    _remindersEnabled = s?.remindersEnabled ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _motivationController.dispose();
    _targetValueController.dispose();
    _targetUnitController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final screenHeight = MediaQuery.sizeOf(context).height;

    return Container(
      constraints: screenHeight > 0
          ? BoxConstraints(maxHeight: screenHeight * 0.9)
          : null,
      decoration: BoxDecoration(
        color: glass.canvasColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadii.lg),
        ),
        border: Border.all(color: glass.headerBorderColor),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              Expanded(
                child: Text(
                  'Edit Resolution',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
              ),
              TextButton(onPressed: _submit, child: const Text('Save')),
            ],
          ),
          if (_errorText != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              _errorText!,
              style: textTheme.bodyMedium?.copyWith(
                color: glass.notAchievedTone.foreground,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    controller: _titleController,
                    maxLength: 120,
                    decoration: const InputDecoration(
                      labelText: 'Resolution Title *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _descController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _motivationController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Why it matters (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  EditResolutionClassificationSection(
                    priority: _priority,
                    category: _category,
                    onPriorityChanged: (p) => setState(() => _priority = p),
                    onCategoryChanged: (c) => setState(() => _category = c),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  EditResolutionTimeframeAndTargetSection(
                    startDate: _startDate,
                    endDate: _endDate,
                    isOngoing: _isOngoing,
                    hasTarget: _hasTarget,
                    targetValueController: _targetValueController,
                    targetUnitController: _targetUnitController,
                    onOngoingChanged: (v) => setState(() {
                      _isOngoing = v;
                      if (v) _endDate = null;
                    }),
                    onPickDate: (isStart) => _pickDate(isStart: isStart),
                    onHasTargetChanged: (v) => setState(() => _hasTarget = v),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Update Schedule Cadence'),
                    value: _editSchedule,
                    onChanged: (v) => setState(() => _editSchedule = v),
                  ),
                  if (_editSchedule)
                    EditResolutionScheduleSection(
                      recurrenceType: _recurrenceType,
                      selectedDaysMask: _selectedDaysMask,
                      weeklyTargetCount: _weeklyTargetCount,
                      intervalDays: _intervalDays,
                      durationController: _durationController,
                      remindersEnabled: _remindersEnabled,
                      onRecurrenceChanged: (v) =>
                          setState(() => _recurrenceType = v),
                      onToggleWeekdayBit: (bit) =>
                          setState(() => _selectedDaysMask ^= bit),
                      onWeeklyTargetChanged: (v) =>
                          setState(() => _weeklyTargetCount = v),
                      onIntervalDaysChanged: (v) =>
                          setState(() => _intervalDays = v),
                      onRemindersChanged: (v) =>
                          setState(() => _remindersEnabled = v),
                    ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: GlassPillButton(
                      label: 'Save Changes',
                      icon: Icons.check_rounded,
                      onPressed: _submit,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    final seed =
        (isStart ? _startDate : _endDate) ??
        LocalDate.fromDateTime(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(seed.year, seed.month, seed.day),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        final local = LocalDate.fromDateTime(picked);
        if (isStart) {
          _startDate = local;
        } else {
          _endDate = local;
        }
      });
    }
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = 'Resolution title is required.');
      return;
    }
    if (!_isOngoing && _endDate == null) {
      setState(
        () => _errorText = 'Choose an end date or mark the goal Ongoing.',
      );
      return;
    }
    if (_startDate != null &&
        !_isOngoing &&
        _endDate != null &&
        _endDate! < _startDate!) {
      setState(() => _errorText = 'End date must be on or after start date.');
      return;
    }

    double? targetValue;
    String? targetUnit;
    if (_hasTarget) {
      targetValue = double.tryParse(_targetValueController.text.trim());
      targetUnit = _targetUnitController.text.trim();
      if (targetValue == null || targetValue <= 0) {
        setState(() => _errorText = 'Target value must be a positive number.');
        return;
      }
      if (targetUnit.isEmpty) {
        setState(() => _errorText = 'Target unit is required.');
        return;
      }
    }

    ScheduleInput? scheduleInput;
    if (_editSchedule) {
      if (_recurrenceType == RecurrenceType.selectedWeekdays &&
          (_selectedDaysMask & ResolutionSchedule.allDaysMask) == 0) {
        setState(() => _errorText = 'Select at least one scheduled weekday.');
        return;
      }
      int? duration;
      final durText = _durationController.text.trim();
      if (durText.isNotEmpty) {
        duration = int.tryParse(durText);
        if (duration == null || duration <= 0) {
          setState(
            () => _errorText = 'Duration must be a positive whole number.',
          );
          return;
        }
      }
      scheduleInput = ScheduleInput(
        recurrenceType: _recurrenceType,
        selectedDaysMask: _recurrenceType == RecurrenceType.selectedWeekdays
            ? _selectedDaysMask
            : ResolutionSchedule.allDaysMask,
        intervalDays: _recurrenceType == RecurrenceType.customInterval
            ? _intervalDays
            : null,
        weeklyTargetCount: _recurrenceType == RecurrenceType.weekly
            ? _weeklyTargetCount
            : null,
        expectedDurationMinutes: duration,
        remindersEnabled: _remindersEnabled,
      );
    }

    final desc = _descController.text.trim();
    final mot = _motivationController.text.trim();

    Navigator.of(context).pop(
      EditResolutionCommand(
        resolutionId: widget.data.resolution.id,
        title: title,
        description: desc.isEmpty ? null : desc,
        clearDescription: desc.isEmpty,
        motivation: mot.isEmpty ? null : mot,
        clearMotivation: mot.isEmpty,
        category: _category,
        priority: _priority,
        startDate: _startDate,
        endDate: _isOngoing ? null : _endDate,
        clearEndDate: _isOngoing,
        targetValue: _hasTarget ? targetValue : null,
        targetUnit: _hasTarget ? targetUnit : null,
        clearTarget: !_hasTarget,
        schedule: scheduleInput,
      ),
    );
  }
}
