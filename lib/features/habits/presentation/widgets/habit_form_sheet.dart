import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/utils/weekday_mask.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../domain/entities/habit.dart';
import '../providers/habit_action_controller.dart';
import '../utils/habit_display_helpers.dart';
import 'habit_recurrence_fields.dart';

/// Opens a Stitch-aligned modal bottom sheet to create or edit a [Habit] within
/// currently approved domain capabilities (`HabitValidator`).
Future<HabitFormInput?> showHabitFormSheet(
  BuildContext context, {
  Habit? existing,
}) {
  return showModalBottomSheet<HabitFormInput>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _HabitFormSheet(existing: existing),
  );
}

class _HabitFormSheet extends StatefulWidget {
  const _HabitFormSheet({this.existing});

  final Habit? existing;

  @override
  State<_HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<_HabitFormSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _qtyController;
  late final TextEditingController _unitController;
  late final TextEditingController _durationController;

  late HabitCategory _category;
  late HabitRecurrenceType _recurrenceType;
  late int _selectedDaysMask;
  late int _intervalDays;
  late bool _remindersEnabled;
  late int _preferredTimeMinutes;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleController = TextEditingController(text: e?.title ?? '');
    _descController = TextEditingController(text: e?.description ?? '');
    _qtyController = TextEditingController(
      text: e?.targetQuantity == null ? '' : e!.targetQuantity.toString(),
    );
    _unitController = TextEditingController(text: e?.quantityUnit ?? '');
    _durationController = TextEditingController(
      text: e?.expectedDurationMinutes == null
          ? ''
          : e!.expectedDurationMinutes.toString(),
    );
    _category = e?.category ?? HabitCategory.healthFitness;
    _recurrenceType = e?.recurrenceType ?? HabitRecurrenceType.daily;
    _selectedDaysMask =
        e?.selectedDaysMask ??
        (WeekdayMask.monday | WeekdayMask.wednesday | WeekdayMask.friday);
    _intervalDays = e?.intervalDays ?? 2;
    _remindersEnabled = e?.remindersEnabled ?? false;
    _preferredTimeMinutes = e?.preferredTimeMinutes ?? 9 * 60;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _qtyController.dispose();
    _unitController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isEdit = widget.existing != null;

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
                  isEdit ? 'Edit Habit' : 'New Habit',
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
                      labelText: 'Habit Title *',
                      hintText: 'e.g., 20 minutes of reading',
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
                  const SizedBox(height: AppSpacing.md),
                  Text('Category', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final c in HabitCategory.values)
                        ChoiceChip(
                          label: Text(HabitDisplayHelpers.categoryLabel(c)),
                          selected: _category == c,
                          onSelected: (_) => setState(() => _category = c),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  HabitRecurrenceFields(
                    recurrenceType: _recurrenceType,
                    selectedDaysMask: _selectedDaysMask,
                    intervalDays: _intervalDays,
                    onRecurrenceChanged: (v) =>
                        setState(() => _recurrenceType = v),
                    onToggleWeekdayBit: (bit) =>
                        setState(() => _selectedDaysMask ^= bit),
                    onIntervalDaysChanged: (v) =>
                        setState(() => _intervalDays = v),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _qtyController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Target Qty (optional)',
                            hintText: 'e.g., 20',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: TextField(
                          controller: _unitController,
                          decoration: const InputDecoration(
                            labelText: 'Unit (if Qty set)',
                            hintText: 'pages / mins',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Expected Duration (minutes, optional)',
                      hintText: 'e.g., 20',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Local Reminder'),
                    value: _remindersEnabled,
                    onChanged: (v) => setState(() => _remindersEnabled = v),
                  ),
                  if (_remindersEnabled)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Preferred Time'),
                      subtitle: Text(
                        '${(_preferredTimeMinutes ~/ 60).toString().padLeft(2, '0')}:'
                        '${(_preferredTimeMinutes % 60).toString().padLeft(2, '0')}',
                      ),
                      trailing: const Icon(Icons.access_time_rounded),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: _preferredTimeMinutes ~/ 60,
                            minute: _preferredTimeMinutes % 60,
                          ),
                        );
                        if (picked != null) {
                          setState(
                            () => _preferredTimeMinutes =
                                picked.hour * 60 + picked.minute,
                          );
                        }
                      },
                    ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: GlassPillButton(
                      label: isEdit ? 'Save Habit Changes' : 'Create Habit',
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

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = 'Habit title is required.');
      return;
    }
    if (_recurrenceType == HabitRecurrenceType.selectedWeekdays &&
        (_selectedDaysMask & WeekdayMask.allDays) == 0) {
      setState(() => _errorText = 'Select at least one weekday.');
      return;
    }

    double? targetQty;
    final qtyText = _qtyController.text.trim();
    if (qtyText.isNotEmpty) {
      targetQty = double.tryParse(qtyText);
      if (targetQty == null || targetQty <= 0) {
        setState(
          () => _errorText = 'Target quantity must be a positive number.',
        );
        return;
      }
      if (_unitController.text.trim().isEmpty) {
        setState(
          () => _errorText = 'Unit is required when target quantity is set.',
        );
        return;
      }
    }

    int? duration;
    final durText = _durationController.text.trim();
    if (durText.isNotEmpty) {
      duration = int.tryParse(durText);
      if (duration == null || duration <= 0) {
        setState(
          () => _errorText = 'Expected duration must be a positive integer.',
        );
        return;
      }
    }

    Navigator.of(context).pop(
      HabitFormInput(
        title: title,
        description: _descController.text,
        category: _category,
        recurrenceType: _recurrenceType,
        selectedDaysMask: _selectedDaysMask,
        intervalDays: _intervalDays,
        targetQuantity: targetQty,
        quantityUnit: _unitController.text,
        expectedDurationMinutes: duration,
        preferredTimeMinutes: _remindersEnabled ? _preferredTimeMinutes : null,
        remindersEnabled: _remindersEnabled,
      ),
    );
  }
}
