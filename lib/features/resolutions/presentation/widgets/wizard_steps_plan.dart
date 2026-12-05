import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/glass_pill_button.dart';
import '../../../../core/widgets/liquid_glass_card.dart';
import '../providers/create_resolution_wizard_controller.dart';

/// Step 4: Optional Measurable Target & Milestones Checklist.
class WizardTargetStep extends StatelessWidget {
  const WizardTargetStep({
    super.key,
    required this.state,
    required this.notifier,
    required this.milestoneController,
  });

  final CreationWizardState state;
  final CreationWizardNotifier notifier;
  final TextEditingController milestoneController;

  static const _unitPresets = [
    'Sessions',
    'Hours',
    'Books',
    'Pages',
    'km',
    'Currency',
    'Custom',
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return LiquidGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Target & Milestones (Optional)', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Set a measurable numeric target'),
            value: state.hasTarget,
            onChanged: notifier.setHasTarget,
          ),
          if (state.hasTarget) ...[
            const SizedBox(height: AppSpacing.xs),
            TextFormField(
              initialValue: state.targetValueText,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Target Value *',
                hintText: 'e.g., 20',
                border: OutlineInputBorder(),
              ),
              onChanged: notifier.setTargetValueText,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Unit', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final unit in _unitPresets)
                  ChoiceChip(
                    label: Text(unit),
                    selected: state.targetUnit == unit,
                    onSelected: (_) => notifier.setTargetUnit(unit),
                  ),
              ],
            ),
            if (state.targetUnit == 'Custom') ...[
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                initialValue: state.customUnitText,
                decoration: const InputDecoration(
                  labelText: 'Custom Unit *',
                  hintText: 'e.g., modules, chapters',
                  border: OutlineInputBorder(),
                ),
                onChanged: notifier.setCustomUnitText,
              ),
            ],
          ],
          const Divider(height: AppSpacing.xl),
          Text('Milestones Checklist (Optional)', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: milestoneController,
                  decoration: const InputDecoration(
                    labelText: 'Add milestone step',
                    hintText: 'e.g., State management',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              GlassPillButton(
                label: 'Add',
                icon: Icons.add_rounded,
                variant: GlassButtonVariant.secondary,
                onPressed: () {
                  notifier.addMilestone(milestoneController.text);
                  milestoneController.clear();
                },
              ),
            ],
          ),
          if (state.milestones.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < state.milestones.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
                title: Text(state.milestones[i]),
                trailing: IconButton(
                  tooltip: 'Remove milestone',
                  constraints: const BoxConstraints(
                    minWidth: AppSizes.minTouchTarget,
                    minHeight: AppSizes.minTouchTarget,
                  ),
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => notifier.removeMilestoneAt(i),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
