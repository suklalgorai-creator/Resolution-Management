import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/app_error_mapper.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../core/widgets/ambient_glass_scaffold.dart';
import '../../../resolutions/presentation/providers/resolution_providers.dart';
import '../../domain/entities/daily_task.dart';
import '../../domain/policies/historical_correction_policy.dart';
import '../providers/today_screen_providers.dart';
import '../widgets/daily_task_card.dart';
import '../widgets/historical_correction_sheet.dart';
import '../widgets/partial_log_bottom_sheet.dart';
import '../widgets/task_activity_history_sheet.dart';
import '../widgets/today_screen_sections.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  String? _busyTaskId;

  @override
  Widget build(BuildContext context) {
    final selectedDate = ref.watch(selectedTodayDateProvider);
    final today = ref.watch(appClockProvider).todayLocal();
    final tasksAsync = ref.watch(tasksForSelectedDateProvider);
    final isFuture = HistoricalCorrectionPolicy.isFutureDate(
      selectedDate,
      today: today,
    );
    final isEditable = HistoricalCorrectionPolicy.isEditableDate(
      selectedDate,
      today: today,
    );

    return AmbientGlassScaffold(
      title: 'Today',
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                TodayDateSwitcherHeader(
                  selectedDate: selectedDate,
                  today: today,
                  onPreviousDay: () => ref
                      .read(selectedTodayDateProvider.notifier)
                      .previousDay(),
                  onNextDay: () =>
                      ref.read(selectedTodayDateProvider.notifier).nextDay(),
                  onGoToToday: () =>
                      ref.read(selectedTodayDateProvider.notifier).goToToday(),
                  onPickDate: () => _pickDate(selectedDate, today),
                ),
                if (!isEditable) ReadOnlyDateBanner(isFuture: isFuture),
                Expanded(
                  child: tasksAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, _) => TodayErrorState(
                      message: AppErrorMapper.toUserMessage(error),
                      onRetry: () =>
                          ref.invalidate(tasksForSelectedDateProvider),
                    ),
                    data: (tasks) {
                      if (tasks.isEmpty) {
                        return TodayEmptyState(
                          isToday: selectedDate == today,
                          onViewGoals: () => context.go(AppRoutes.resolutions),
                        );
                      }
                      final summary = TodaySummary.fromTasks(tasks);
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.xs,
                          AppSpacing.md,
                          AppSpacing.xl,
                        ),
                        itemCount: tasks.length + 1,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return TodaySummaryCard(summary: summary);
                          }
                          final task = tasks[index - 1];
                          final taskEditable =
                              isEditable &&
                              HistoricalCorrectionPolicy.isEditableDate(
                                task.localDate,
                                today: today,
                              );
                          return DailyTaskCard(
                            key: ValueKey('daily-task-${task.id}'),
                            task: task,
                            isEditable: taskEditable,
                            isBusy: _busyTaskId == task.id,
                            onStart: () => _runTaskAction(
                              task.id,
                              () => ref
                                  .read(todayTaskActionProvider)
                                  .startTask(task),
                            ),
                            onComplete: () => _runTaskAction(
                              task.id,
                              () => ref
                                  .read(todayTaskActionProvider)
                                  .completeTask(task),
                            ),
                            onPartial: () => _handlePartial(task),
                            onSkip: () => _runTaskAction(
                              task.id,
                              () => ref
                                  .read(todayTaskActionProvider)
                                  .skipTask(task),
                            ),
                            onUndo: () => _runTaskAction(
                              task.id,
                              () => ref
                                  .read(todayTaskActionProvider)
                                  .undoTask(task),
                            ),
                            onCorrect: () => _handleCorrect(task),
                            onViewHistory: () => _handleViewHistory(task),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate(LocalDate selectedDate, LocalDate today) async {
    final first = today.addDays(-365);
    final last = today.addDays(14);
    final initial = selectedDate < first
        ? first
        : (selectedDate > last ? last : selectedDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(first.year, first.month, first.day),
      lastDate: DateTime(last.year, last.month, last.day),
    );
    if (picked == null || !mounted) return;
    ref
        .read(selectedTodayDateProvider.notifier)
        .selectDate(LocalDate.fromDateTime(picked));
  }

  Future<void> _handlePartial(DailyTask task) async {
    final input = await showPartialLogBottomSheet(context, task: task);
    if (input == null || !mounted) return;
    await _runTaskAction(
      task.id,
      () => ref
          .read(todayTaskActionProvider)
          .logPartialTask(
            task,
            actualQuantity: input.actualQuantity,
            quantityUnit: task.quantityUnit,
            actualDurationMinutes: input.actualDurationMinutes,
            note: input.note,
          ),
    );
  }

  Future<void> _handleCorrect(DailyTask task) async {
    setState(() => _busyTaskId = task.id);
    String? currentLogId;
    try {
      final history = await ref
          .read(todayTaskActionProvider)
          .getTaskHistory(task.id);
      currentLogId = history.currentLog?.id;
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppErrorMapper.toUserMessage(error))),
        );
      }
      if (mounted) setState(() => _busyTaskId = null);
      return;
    }
    if (!mounted) return;
    setState(() => _busyTaskId = null);

    final input = await showHistoricalCorrectionSheet(context, task: task);
    if (input == null || !mounted) return;
    await _runTaskAction(
      task.id,
      () => ref
          .read(todayTaskActionProvider)
          .correctHistoricalActivity(
            task,
            correctedStatus: input.correctedStatus,
            actualQuantity: input.actualQuantity,
            quantityUnit: task.quantityUnit,
            actualDurationMinutes: input.actualDurationMinutes,
            note: input.note,
            expectedCurrentLogId: currentLogId,
          ),
    );
  }

  Future<void> _handleViewHistory(DailyTask task) async {
    setState(() => _busyTaskId = task.id);
    try {
      final historyView = await ref
          .read(todayTaskActionProvider)
          .getTaskHistory(task.id);
      if (!mounted) return;
      await showTaskActivityHistorySheet(
        context,
        task: task,
        historyView: historyView,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppErrorMapper.toUserMessage(error))),
      );
    } finally {
      if (mounted) {
        setState(() => _busyTaskId = null);
      }
    }
  }

  Future<void> _runTaskAction(
    String taskId,
    Future<void> Function() action,
  ) async {
    setState(() => _busyTaskId = taskId);
    try {
      await action();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppErrorMapper.toUserMessage(error))),
      );
    } finally {
      if (mounted) {
        setState(() => _busyTaskId = null);
      }
    }
  }
}
