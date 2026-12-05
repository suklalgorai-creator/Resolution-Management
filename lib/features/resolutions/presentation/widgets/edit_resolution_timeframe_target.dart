import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/local_date.dart';
import '../../domain/entities/resolution.dart';
import '../utils/resolution_display_helpers.dart';

/// Priority & Category selectors for [showEditResolutionSheet].
class EditResolutionClassificationSection extends StatelessWidget {
  const EditResolutionClassificationSection({
    super.key,
    required this.priority,
    required this.category,
    required this.onPriorityChanged,
    required this.onCategoryChanged,
  });

  final ResolutionPriority priority;
  final ResolutionCategory category;
  final ValueChanged<ResolutionPriority> onPriorityChanged;
  final ValueChanged<ResolutionCategory> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Priority', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final p in ResolutionPriority.values)
              ChoiceChip(
                label: Text(ResolutionDisplayHelpers.priorityLabel(p)),
                selected: priority == p,
                onSelected: (_) => onPriorityChanged(p),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Category', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final c in ResolutionCategory.values)
              ChoiceChip(
                label: Text(ResolutionDisplayHelpers.categoryLabel(c)),
                selected: category == c,
                onSelected: (_) => onCategoryChanged(c),
              ),
          ],
        ),
      ],
    );
  }
}

/// Timeframe & numeric target sub-form for [showEditResolutionSheet].
class EditResolutionTimeframeAndTargetSection extends StatelessWidget {
  const EditResolutionTimeframeAndTargetSection({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.isOngoing,
    required this.hasTarget,
    required this.targetValueController,
    required this.targetUnitController,
    required this.onOngoingChanged,
    required this.onPickDate,
    required this.onHasTargetChanged,
  });

  final LocalDate? startDate;
  final LocalDate? endDate;
  final bool isOngoing;
  final bool hasTarget;
  final TextEditingController targetValueController;
  final TextEditingController targetUnitController;
  final ValueChanged<bool> onOngoingChanged;
  final ValueChanged<bool> onPickDate;
  final ValueChanged<bool> onHasTargetChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Timeframe', style: textTheme.titleMedium),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Ongoing (No deadline)'),
          value: isOngoing,
          onChanged: onOngoingChanged,
        ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => onPickDate(true),
                icon: const Icon(Icons.event_rounded, size: 18),
                label: Text(
                  startDate == null
                      ? 'Set Start'
                      : 'Start: ${startDate!.toIsoString()}',
                ),
              ),
            ),
            if (!isOngoing) ...[
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => onPickDate(false),
                  icon: const Icon(Icons.flag_rounded, size: 18),
                  label: Text(
                    endDate == null
                        ? 'Set End Date'
                        : 'End: ${endDate!.toIsoString()}',
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Measurable Numeric Target'),
          value: hasTarget,
          onChanged: onHasTargetChanged,
        ),
        if (hasTarget)
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: targetValueController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Target Value *',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: TextField(
                  controller: targetUnitController,
                  decoration: const InputDecoration(
                    labelText: 'Unit *',
                    hintText: 'books / km',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
