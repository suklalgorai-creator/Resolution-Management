import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/liquid_glass_theme.dart';
import '../../../../core/widgets/glass_status_badge.dart';
import '../../domain/entities/activity_execution_result.dart';
import '../../domain/entities/activity_log.dart';
import '../../domain/entities/daily_task.dart';

Future<void> showTaskActivityHistorySheet(
  BuildContext context, {
  required DailyTask task,
  required TaskActivityHistoryView historyView,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) =>
        _TaskActivityHistorySheet(task: task, historyView: historyView),
  );
}

class _TaskActivityHistorySheet extends StatelessWidget {
  const _TaskActivityHistorySheet({
    required this.task,
    required this.historyView,
  });

  final DailyTask task;
  final TaskActivityHistoryView historyView;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = context.glass;
    final logs = historyView.historyNewestFirst;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.55,
      minChildSize: 0.35,
      maxChildSize: 0.85,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Activity History',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          '${task.titleSnapshot} • ${task.localDate}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: glass.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    constraints: const BoxConstraints(
                      minWidth: AppSizes.minTouchTarget,
                      minHeight: AppSizes.minTouchTarget,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (logs.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text('No activity logs recorded for this task yet.'),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    itemCount: logs.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: AppSpacing.md),
                    itemBuilder: (context, index) =>
                        _ActivityLogTile(log: logs[index]),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ActivityLogTile extends StatelessWidget {
  const _ActivityLogTile({required this.log});

  final ActivityLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = context.glass;
    final timestamp = DateTime.fromMillisecondsSinceEpoch(
      log.occurredAtUtcMillis,
      isUtc: true,
    ).toLocal();
    final timeStr =
        '${timestamp.year}-${_two(timestamp.month)}-${_two(timestamp.day)} '
        '${_two(timestamp.hour)}:${_two(timestamp.minute)}';

    final details = <String>[];
    if (log.actualQuantity != null) {
      final unit = log.quantityUnit?.trim();
      details.add(
        unit != null && unit.isNotEmpty
            ? '${log.actualQuantity} $unit'
            : '${log.actualQuantity}',
      );
    }
    if (log.actualDurationMinutes != null) {
      details.add('${log.actualDurationMinutes} min');
    }
    if (log.note != null && log.note!.trim().isNotEmpty) {
      details.add(log.note!.trim());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                log.eventType.storageKey.replaceAll('_', ' ').toUpperCase(),
                style: theme.textTheme.labelLarge,
              ),
            ),
            if (log.isCurrent)
              GlassStatusBadge(
                label: 'Current',
                icon: Icons.check_circle_outline_rounded,
                tone: glass.activeTone,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          timeStr,
          style: theme.textTheme.bodySmall?.copyWith(
            color: glass.textSecondary,
          ),
        ),
        if (details.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(details.join(' • '), style: theme.textTheme.bodyMedium),
        ],
      ],
    );
  }

  String _two(int value) => value.toString().padLeft(2, '0');
}
