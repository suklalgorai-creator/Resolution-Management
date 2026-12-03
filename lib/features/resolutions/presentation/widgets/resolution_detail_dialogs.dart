import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../domain/entities/resolution.dart';
import '../../domain/entities/resolution_pause_record.dart';
import '../utils/resolution_display_helpers.dart';

Future<({String title, ResolutionPriority priority})?> showEditResolutionDialog(
  BuildContext context,
  Resolution resolution,
) {
  return showDialog<({String title, ResolutionPriority priority})>(
    context: context,
    builder: (_) => _EditResolutionDialog(
      initialTitle: resolution.title,
      initialPriority: resolution.priority,
    ),
  );
}

Future<double?> showLogTargetDialog(BuildContext context, String? unitLabel) {
  return showDialog<double>(
    context: context,
    builder: (_) => _LogTargetDialog(unitLabel: unitLabel),
  );
}

Future<({PausePolicy policy, String reason})?> showPauseResolutionDialog(
  BuildContext context,
) {
  return showDialog<({PausePolicy policy, String reason})>(
    context: context,
    builder: (_) => const _PauseResolutionDialog(),
  );
}

Future<String?> showNotAchievedDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const _NotAchievedDialog(),
  );
}

Future<bool> showActionConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

class _EditResolutionDialog extends StatefulWidget {
  const _EditResolutionDialog({
    required this.initialTitle,
    required this.initialPriority,
  });

  final String initialTitle;
  final ResolutionPriority initialPriority;

  @override
  State<_EditResolutionDialog> createState() => _EditResolutionDialogState();
}

class _EditResolutionDialogState extends State<_EditResolutionDialog> {
  late final TextEditingController _titleController;
  late ResolutionPriority _selectedPriority;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _selectedPriority = widget.initialPriority;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Resolution'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              maxLength: 120,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final p in ResolutionPriority.values)
                  ChoiceChip(
                    label: Text(ResolutionDisplayHelpers.priorityLabel(p)),
                    selected: _selectedPriority == p,
                    onSelected: (_) => setState(() => _selectedPriority = p),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(
            context,
          ).pop((title: _titleController.text, priority: _selectedPriority)),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _LogTargetDialog extends StatefulWidget {
  const _LogTargetDialog({required this.unitLabel});

  final String? unitLabel;

  @override
  State<_LogTargetDialog> createState() => _LogTargetDialogState();
}

class _LogTargetDialogState extends State<_LogTargetDialog> {
  final _valueController = TextEditingController();

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unit = widget.unitLabel ?? 'units';
    return AlertDialog(
      title: Text('Log ${widget.unitLabel ?? "Progress"}'),
      content: TextField(
        controller: _valueController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: 'Amount ($unit)',
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final parsed = double.tryParse(_valueController.text.trim()) ?? 0;
            Navigator.of(context).pop(parsed);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _PauseResolutionDialog extends StatefulWidget {
  const _PauseResolutionDialog();

  @override
  State<_PauseResolutionDialog> createState() => _PauseResolutionDialogState();
}

class _PauseResolutionDialogState extends State<_PauseResolutionDialog> {
  final _reasonController = TextEditingController();
  PausePolicy _policy = PausePolicy.extendDeadline;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pause Resolution'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            RadioGroup<PausePolicy>(
              groupValue: _policy,
              onChanged: (value) {
                if (value != null) setState(() => _policy = value);
              },
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<PausePolicy>(
                    contentPadding: EdgeInsets.zero,
                    value: PausePolicy.extendDeadline,
                    title: Text('Extend deadline when resumed'),
                  ),
                  RadioListTile<PausePolicy>(
                    contentPadding: EdgeInsets.zero,
                    value: PausePolicy.keepDeadline,
                    title: Text('Keep original deadline'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(
            context,
          ).pop((policy: _policy, reason: _reasonController.text)),
          child: const Text('Pause'),
        ),
      ],
    );
  }
}

class _NotAchievedDialog extends StatefulWidget {
  const _NotAchievedDialog();

  @override
  State<_NotAchievedDialog> createState() => _NotAchievedDialogState();
}

class _NotAchievedDialogState extends State<_NotAchievedDialog> {
  final _reasonController = TextEditingController();

  static const _presets = [
    'Target was too ambitious',
    'Circumstances changed',
    'Priorities changed',
    'Schedule was unsuitable',
  ];

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Close as Not Achieved'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your progress and history will remain preserved. Optional '
              'reflection:',
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final tag in _presets)
                  ActionChip(
                    label: Text(tag),
                    onPressed: () => _reasonController.text = tag,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _reasonController,
              decoration: const InputDecoration(
                labelText: 'Reflection (optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_reasonController.text),
          child: const Text('Close Resolution'),
        ),
      ],
    );
  }
}
