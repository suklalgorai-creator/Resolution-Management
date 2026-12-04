import '../../../../core/utils/clock.dart';
import '../../../resolutions/domain/exceptions/domain_exceptions.dart';
import '../entities/activity_execution_result.dart';
import '../entities/activity_log.dart';
import '../entities/daily_task.dart';
import '../enums/activity_log_event_type.dart';
import '../enums/activity_source_type.dart';
import '../enums/daily_task_status.dart';
import '../policies/activity_execution_validator.dart';
import '../policies/daily_task_lifecycle_policy.dart';
import '../policies/historical_correction_policy.dart';
import '../ports/target_attribution_port.dart';
import '../repositories/daily_accountability_repository.dart';

/// Shared transactional orchestrator for Phase 5.3 task execution workflows.
///
/// Enforces task existence, ownership checks, 30-day calendar policy,
/// lifecycle rules, supersession integrity, duplicate idempotency, and atomic
/// `DailyTask` + `ActivityLog` + `TargetProgress` commits inside one SQLite tx.
final class TaskTransitionExecutor {
  const TaskTransitionExecutor({
    required DailyAccountabilityRepository dailyRepository,
    required AppClock clock,
    required String Function() idGenerator,
    ActivityTargetAttributionPort targetAttributionPort =
        const NoopActivityTargetAttributionPort(),
  }) : _dailyRepository = dailyRepository,
       _clock = clock,
       _idGenerator = idGenerator,
       _targetAttributionPort = targetAttributionPort;

  final DailyAccountabilityRepository _dailyRepository;
  final AppClock _clock;
  final String Function() _idGenerator;
  final ActivityTargetAttributionPort _targetAttributionPort;

  Future<TaskExecutionResult> transition({
    required String taskId,
    required DailyTaskStatus targetStatus,
    ActivityLogEventType? explicitEventType,
    ActivitySourceType? expectedSourceType,
    String? expectedSourceId,
    DailyTaskStatus? expectedCurrentStatus,
    String? expectedCurrentLogId,
    bool allowIdempotentRepeat = true,
    bool allowSameResolvedOutcomeAmendment = false,
    bool isReversal = false,
    bool isSystemRollover = false,
    ValidatedActivityPayload Function(DailyTask task)? resolvePayload,
    String? note,
  }) async {
    final today = _clock.todayLocal();
    final nowUtcMillis = _clock.nowUtc().millisecondsSinceEpoch;
    final timezone = _clock.currentTimezoneName();
    final normalizedNote = ActivityExecutionValidator.normalizeOptionalText(
      note,
    );
    double? updatedAchievedValue;

    final commit = await _dailyRepository.executeTaskTransition(
      taskId: taskId,
      planTransition: (snapshot) {
        final task = snapshot.task;
        final currentLog = snapshot.currentLog;

        ActivityExecutionValidator.assertTaskAssociation(
          task,
          expectedSourceType: expectedSourceType,
          expectedSourceId: expectedSourceId,
        );

        final payload = resolvePayload != null
            ? resolvePayload(task)
            : (
                actualQuantity: null,
                quantityUnit: null,
                actualDurationMinutes: null,
                note: normalizedNote,
              );
        if (payload.actualQuantity != null &&
            (!payload.actualQuantity!.isFinite ||
                payload.actualQuantity! < 0)) {
          throw const DomainValidationException(
            'Activity quantity must be finite and non-negative.',
          );
        }
        if (payload.actualDurationMinutes != null &&
            payload.actualDurationMinutes! < 0) {
          throw const DomainValidationException(
            'Activity duration cannot be negative.',
          );
        }
        final expectedEvent =
            explicitEventType ?? _eventTypeForStatus(targetStatus);

        if (allowIdempotentRepeat &&
            expectedEvent != null &&
            ActivityExecutionValidator.hasEquivalentOutcome(
              task: task,
              currentLog: currentLog,
              targetStatus: targetStatus,
              expectedEventType: expectedEvent,
              actualQuantity: payload.actualQuantity,
              quantityUnit: payload.quantityUnit,
              actualDurationMinutes: payload.actualDurationMinutes,
              note: payload.note,
            ) &&
            (expectedCurrentLogId == null ||
                currentLog?.id == expectedCurrentLogId)) {
          return TaskTransitionPlan.noOp(task);
        }

        if (allowIdempotentRepeat &&
            expectedEvent == null &&
            task.status == targetStatus &&
            !isReversal &&
            expectedCurrentLogId == null) {
          return TaskTransitionPlan.noOp(task);
        }

        if (expectedCurrentStatus != null &&
            task.status != expectedCurrentStatus) {
          throw InvalidLifecycleTransitionException(
            'DailyTask "${task.id}" state changed concurrently: expected '
            '"${expectedCurrentStatus.storageKey}", found '
            '"${task.status.storageKey}".',
          );
        }

        if (isReversal) {
          if (expectedCurrentLogId != null &&
              currentLog?.id != expectedCurrentLogId) {
            throw InvalidLifecycleTransitionException(
              'Activity history changed concurrently: expected current log '
              '"$expectedCurrentLogId", found "${currentLog?.id}".',
            );
          }
          DailyTaskLifecyclePolicy.assertValidReversalWithHistory(
            task: task,
            existingLogs: snapshot.logs,
            targetStatus: targetStatus,
            today: today,
          );
        } else if (allowSameResolvedOutcomeAmendment &&
            task.status == targetStatus &&
            task.status.isResolved &&
            task.status != DailyTaskStatus.missed) {
          HistoricalCorrectionPolicy.assertEditable(
            task.localDate,
            today: today,
          );
        } else {
          if (!isSystemRollover) {
            HistoricalCorrectionPolicy.assertEditable(
              task.localDate,
              today: today,
            );
          }
          DailyTaskLifecyclePolicy.assertTransitionAllowed(
            from: task.status,
            to: targetStatus,
            taskDate: task.localDate,
            today: today,
            isSystemRollover: isSystemRollover,
          );
        }

        final needsLog = DailyTaskLifecyclePolicy.requiresActivityLog(
          from: task.status,
          to: targetStatus,
          isReversal: isReversal,
        );

        ActivityLog? newLog;
        if (needsLog) {
          final eventType =
              expectedEvent ??
              (throw DomainValidationException(
                'No ActivityLogEventType defined for status "${targetStatus.storageKey}".',
              ));
          final newLogId = _idGenerator();
          final validatedParent =
              ActivityExecutionValidator.resolveAndValidateSupersessionParent(
                task: task,
                existingLogs: snapshot.logs,
                newLogId: newLogId,
                expectedCurrentLogId: expectedCurrentLogId,
              );
          newLog = ActivityLog(
            id: newLogId,
            dailyTaskId: task.id,
            sourceType: task.sourceType,
            sourceId: task.sourceId,
            loggedLocalDate: task.localDate,
            eventType: eventType,
            actualQuantity: payload.actualQuantity,
            quantityUnit: payload.quantityUnit,
            actualDurationMinutes: payload.actualDurationMinutes,
            note: payload.note,
            supersedesLogId: validatedParent?.id,
            isCurrent: true,
            timezone: timezone,
            occurredAtUtcMillis: nowUtcMillis,
            createdAtUtcMillis: nowUtcMillis,
          );
        }

        final updatedTask = task.copyWith(
          status: targetStatus,
          updatedAtUtcMillis: nowUtcMillis,
          completedAtUtcMillis: targetStatus == DailyTaskStatus.completed
              ? nowUtcMillis
              : null,
        );

        return TaskTransitionPlan.commit(
          updatedTask: updatedTask,
          newLog: newLog,
        );
      },
      onCommittedInTx: (updatedTask, newLog, priorLogs) async {
        if (newLog == null) return;
        updatedAchievedValue = await _targetAttributionPort
            .syncTaskActivityProgress(
              task: updatedTask,
              newLog: newLog,
              priorTaskActivityLogIds: priorLogs
                  .map((l) => l.id)
                  .toList(growable: false),
            );
      },
    );

    return TaskExecutionResult(
      task: commit.task,
      activityLog: commit.activityLog,
      wasIdempotentNoOp: commit.wasNoOp,
      updatedTargetAchievedValue: updatedAchievedValue,
    );
  }

  static ActivityLogEventType? _eventTypeForStatus(DailyTaskStatus status) {
    return switch (status) {
      DailyTaskStatus.completed => ActivityLogEventType.completed,
      DailyTaskStatus.partiallyCompleted =>
        ActivityLogEventType.partiallyCompleted,
      DailyTaskStatus.intentionallySkipped =>
        ActivityLogEventType.intentionallySkipped,
      DailyTaskStatus.missed => ActivityLogEventType.missed,
      DailyTaskStatus.notStarted || DailyTaskStatus.inProgress => null,
    };
  }
}
