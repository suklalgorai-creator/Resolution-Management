import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../../domain/entities/daily_task.dart';
import '../../domain/enums/daily_task_status.dart';

final class HistoricalCorrectionInput {
  const HistoricalCorrectionInput({
    required this.correctedStatus,
    this.actualQuantity,
    this.actualDurationMinutes,
    this.note,
  });

  final DailyTaskStatus correctedStatus;
  final double? actualQuantity;
  final int? actualDurationMinutes;
  final String? note;
}

Future<HistoricalCorrectionInput?> showHistoricalCorrectionSheet(
  BuildContext context, {
  required DailyTask task,
}) {
  return showModalBottomSheet<HistoricalCorrectionInput>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _HistoricalCorrectionSheet(task: task),
  );
}

class _HistoricalCorrectionSheet extends StatefulWidget {
  const _HistoricalCorrectionSheet({required this.task});

  final DailyTask task;

  @override
  State<_HistoricalCorrectionSheet> createState() =>
      _HistoricalCorrectionSheetState();
}

class _HistoricalCorrectionSheetState
    extends State<_HistoricalCorrectionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _durationController = TextEditingController();
  final _noteController = TextEditingController();
  late DailyTaskStatus _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedStatus = switch (widget.task.status) {
      DailyTaskStatus.partiallyCompleted => DailyTaskStatus.partiallyCompleted,
      DailyTaskStatus.intentionallySkipped =>
        DailyTaskStatus.intentionallySkipped,
      _ => DailyTaskStatus.completed,
    };
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _durationController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = context.glass;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final unit = widget.task.quantityUnit?.trim();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Correct Activity Record',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                '${widget.task.titleSnapshot} (${widget.task.localDate})',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: glass.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              LiquidGlassCard(
                accent: GlassAccent.violet,
                borderRadius: AppRadii.sm,
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 18,
                      color: glass.accentViolet,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'Appends a superseding audit log entry and updates linked goal progress if applicable. Prior logs remain preserved.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<DailyTaskStatus>(
                initialValue: _selectedStatus,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Corrected status',
                ),
                items: const [
                  DropdownMenuItem(
                    value: DailyTaskStatus.completed,
                    child: Text('Completed'),
                  ),
                  DropdownMenuItem(
                    value: DailyTaskStatus.partiallyCompleted,
                    child: Text('Partially Completed'),
                  ),
                  DropdownMenuItem(
                    value: DailyTaskStatus.intentionallySkipped,
                    child: Text('Intentionally Skipped'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedStatus = value);
                  }
                },
              ),
              if (_selectedStatus != DailyTaskStatus.intentionallySkipped) ...[
                if (widget.task.plannedQuantity != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: _quantityController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: unit != null && unit.isNotEmpty
                          ? 'Actual ($unit)'
                          : 'Actual quantity',
                      hintText: 'Planned: ${widget.task.plannedQuantity}',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return null;
                      final parsed = double.tryParse(value.trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Enter a positive number';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _durationController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Duration (minutes)',
                    hintText: widget.task.expectedDurationMinutes != null
                        ? 'Expected: ${widget.task.expectedDurationMinutes} min'
                        : 'Optional',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    final parsed = int.tryParse(value.trim());
                    if (parsed == null || parsed <= 0) {
                      return 'Enter positive minutes';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Correction note (optional)',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  GlassPillButton(
                    label: 'Review & Confirm',
                    onPressed: _confirmAndSubmit,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmAndSubmit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final statusLabel = switch (_selectedStatus) {
      DailyTaskStatus.completed => 'Completed',
      DailyTaskStatus.partiallyCompleted => 'Partially Completed',
      DailyTaskStatus.intentionallySkipped => 'Intentionally Skipped',
      _ => _selectedStatus.storageKey,
    };

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Historical Correction'),
        content: Text(
          'Update "${widget.task.titleSnapshot}" on ${widget.task.localDate} '
          'to "$statusLabel"? This creates a new superseding activity log entry.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm Correction'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final isSkipped = _selectedStatus == DailyTaskStatus.intentionallySkipped;
    final qty = isSkipped
        ? null
        : double.tryParse(_quantityController.text.trim());
    final duration = isSkipped
        ? null
        : int.tryParse(_durationController.text.trim());
    final note = _noteController.text.trim();

    Navigator.of(context).pop(
      HistoricalCorrectionInput(
        correctedStatus: _selectedStatus,
        actualQuantity: qty,
        actualDurationMinutes: duration,
        note: note.isEmpty ? null : note,
      ),
    );
  }
}
