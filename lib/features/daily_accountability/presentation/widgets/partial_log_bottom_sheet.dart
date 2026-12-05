import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../domain/entities/daily_task.dart';

final class PartialLogInput {
  const PartialLogInput({
    this.actualQuantity,
    this.actualDurationMinutes,
    this.note,
  });

  final double? actualQuantity;
  final int? actualDurationMinutes;
  final String? note;
}

Future<PartialLogInput?> showPartialLogBottomSheet(
  BuildContext context, {
  required DailyTask task,
}) {
  return showModalBottomSheet<PartialLogInput>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _PartialLogSheet(task: task),
  );
}

class _PartialLogSheet extends StatefulWidget {
  const _PartialLogSheet({required this.task});

  final DailyTask task;

  @override
  State<_PartialLogSheet> createState() => _PartialLogSheetState();
}

class _PartialLogSheetState extends State<_PartialLogSheet> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _durationController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _quantityController.dispose();
    _durationController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _adjustDuration(int deltaMinutes) {
    final current = int.tryParse(_durationController.text.trim()) ?? 0;
    final next = (current + deltaMinutes).clamp(0, 1440);
    setState(() {
      _durationController.text = next > 0 ? '$next' : '';
    });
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
              Text('Log Partial Progress', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                widget.task.titleSnapshot,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: glass.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (widget.task.plannedQuantity != null) ...[
                TextFormField(
                  controller: _quantityController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: unit != null && unit.isNotEmpty
                        ? 'Completed ($unit)'
                        : 'Completed quantity',
                    hintText: 'Target: ${widget.task.plannedQuantity}',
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
                const SizedBox(height: AppSpacing.sm),
              ],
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
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _adjustDuration(-5),
                      child: const Text('-5 min'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _adjustDuration(5),
                      child: const Text('+5 min'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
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
                  GlassPillButton(label: 'Save Progress', onPressed: _submit),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final qty = double.tryParse(_quantityController.text.trim());
    final duration = int.tryParse(_durationController.text.trim());
    final note = _noteController.text.trim();

    Navigator.of(context).pop(
      PartialLogInput(
        actualQuantity: qty,
        actualDurationMinutes: duration,
        note: note.isEmpty ? null : note,
      ),
    );
  }
}
