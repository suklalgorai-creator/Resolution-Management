import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/daily_accountability/data/datasources/daily_accountability_local_datasource.dart';
import 'package:resolution_assistant/features/daily_accountability/data/repositories/drift_daily_accountability_repository.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/activity_log.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/entities/daily_task.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_log_event_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/activity_source_type.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/enums/daily_task_status.dart';
import 'package:resolution_assistant/features/daily_accountability/domain/value_objects/daily_task_source_key.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

DailyTask _buildTask({
  required String id,
  ActivitySourceType sourceType = ActivitySourceType.resolution,
  String sourceId = 'res-1',
  required LocalDate localDate,
  int slotIndex = 0,
  String titleSnapshot = 'Practice Guitar',
  int? preferredTimeMinutes = 480,
  DailyTaskStatus status = DailyTaskStatus.notStarted,
  int createdAt = 1000,
  int updatedAt = 1000,
  int? completedAt,
}) {
  return DailyTask(
    id: id,
    sourceType: sourceType,
    sourceId: sourceId,
    scheduleVersionId: 'sched-1',
    localDate: localDate,
    slotIndex: slotIndex,
    titleSnapshot: titleSnapshot,
    categorySnapshot: 'learning',
    preferredTimeMinutes: preferredTimeMinutes,
    expectedDurationMinutes: 30,
    plannedQuantity: 1,
    quantityUnit: 'session',
    status: status,
    timezone: 'Asia/Kolkata',
    createdAtUtcMillis: createdAt,
    updatedAtUtcMillis: updatedAt,
    completedAtUtcMillis: completedAt,
  );
}

ActivityLog _buildLog({
  required String id,
  required String dailyTaskId,
  required LocalDate loggedLocalDate,
  required ActivityLogEventType eventType,
  ActivitySourceType sourceType = ActivitySourceType.resolution,
  String sourceId = 'res-1',
  double? actualQuantity = 1,
  String? supersedesLogId,
  bool isCurrent = true,
  int occurredAt = 2000,
}) {
  return ActivityLog(
    id: id,
    dailyTaskId: dailyTaskId,
    sourceType: sourceType,
    sourceId: sourceId,
    loggedLocalDate: loggedLocalDate,
    eventType: eventType,
    actualQuantity: actualQuantity,
    quantityUnit: 'session',
    actualDurationMinutes: 25,
    supersedesLogId: supersedesLogId,
    isCurrent: isCurrent,
    timezone: 'Asia/Kolkata',
    occurredAtUtcMillis: occurredAt,
    createdAtUtcMillis: occurredAt,
  );
}

void main() {
  late AppDatabase db;
  late DriftDailyAccountabilityRepository repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = DriftDailyAccountabilityRepository(
      DailyAccountabilityLocalDataSource(db),
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('DriftDailyAccountabilityRepository', () {
    test(
      'saves, fetches by id/sourceKey, watches by date, and queries bounded range',
      () async {
        final d1 = const LocalDate(2026, 6, 15);
        final d2 = const LocalDate(2026, 6, 16);
        final d3 = const LocalDate(2026, 6, 17);

        expect(
          () => repository.saveOrUpdateTask(
            _buildTask(id: 'bad', localDate: d1, titleSnapshot: '   '),
          ),
          throwsA(isA<DomainValidationException>()),
        );

        final task1 = _buildTask(
          id: 'task-1',
          localDate: d1,
          preferredTimeMinutes: 540,
        );
        final task2 = _buildTask(
          id: 'task-2',
          sourceType: ActivitySourceType.habit,
          sourceId: 'hab-1',
          localDate: d1,
          preferredTimeMinutes: 420,
          titleSnapshot: 'Hydrate',
        );
        final task3 = _buildTask(id: 'task-3', localDate: d2);
        final task4 = _buildTask(id: 'task-4', localDate: d3);

        await repository.saveOrUpdateTask(task1);
        await repository.saveOrUpdateTask(task2);
        await repository.saveOrUpdateTask(task3);
        await repository.saveOrUpdateTask(task4);

        final fetched = await repository.getTaskById('task-1');
        expect(fetched?.titleSnapshot, 'Practice Guitar');

        final byKey = await repository.findTaskBySourceKey(
          DailyTaskSourceKey(
            sourceType: ActivitySourceType.resolution,
            sourceId: 'res-1',
            localDate: d1,
          ),
        );
        expect(byKey?.id, 'task-1');

        // Duplicate sourceKey under a different ID must fail unique index.
        await expectLater(
          repository.saveOrUpdateTask(
            _buildTask(id: 'task-1-dup', localDate: d1),
          ),
          throwsA(isA<SqliteException>()),
        );

        final forD1 = await repository.getTasksForDate(d1);
        // Sorted by preferredTimeMinutes ascending: task-2 (420) before task-1 (540).
        expect(forD1.map((t) => t.id), ['task-2', 'task-1']);

        final watched = await repository.watchTasksForDate(d2).first;
        expect(watched.map((t) => t.id), ['task-3']);

        final inRange = await repository.getTasksInRange(
          BoundedDateRange(fromDate: d1, toDateInclusive: d2),
        );
        expect(inRange.map((t) => t.id), ['task-2', 'task-1', 'task-3']);
      },
    );

    test(
      'records activity logs atomically while preserving correction/reversal history',
      () async {
        final d1 = const LocalDate(2026, 6, 15);
        final initial = _buildTask(id: 'task-1', localDate: d1);
        await repository.saveOrUpdateTask(initial);

        // Validation guards.
        expect(
          () => repository.recordActivityAndTransitionTask(
            updatedTask: initial,
            newLog: _buildLog(
              id: 'log-bad-id',
              dailyTaskId: 'other-task',
              loggedLocalDate: d1,
              eventType: ActivityLogEventType.completed,
            ),
          ),
          throwsA(isA<DomainValidationException>()),
        );
        expect(
          () => repository.recordActivityAndTransitionTask(
            updatedTask: initial,
            newLog: _buildLog(
              id: 'log-bad-curr',
              dailyTaskId: 'task-1',
              loggedLocalDate: d1,
              eventType: ActivityLogEventType.completed,
              isCurrent: false,
            ),
          ),
          throwsA(isA<DomainValidationException>()),
        );

        // First transition: partial completion.
        await repository.recordActivityAndTransitionTask(
          updatedTask: initial.copyWith(
            status: DailyTaskStatus.partiallyCompleted,
            updatedAtUtcMillis: 2000,
          ),
          newLog: _buildLog(
            id: 'log-1',
            dailyTaskId: 'task-1',
            loggedLocalDate: d1,
            eventType: ActivityLogEventType.partiallyCompleted,
            actualQuantity: 0.5,
            occurredAt: 2000,
          ),
        );

        // Second transition: full completion superseding log-1.
        await repository.recordActivityAndTransitionTask(
          updatedTask: initial.copyWith(
            status: DailyTaskStatus.completed,
            updatedAtUtcMillis: 3000,
            completedAtUtcMillis: 3000,
          ),
          newLog: _buildLog(
            id: 'log-2',
            dailyTaskId: 'task-1',
            loggedLocalDate: d1,
            eventType: ActivityLogEventType.completed,
            actualQuantity: 1.0,
            supersedesLogId: 'log-1',
            occurredAt: 3000,
          ),
        );

        // Third transition: reversal superseding log-2.
        await repository.recordActivityAndTransitionTask(
          updatedTask: initial.copyWith(
            status: DailyTaskStatus.notStarted,
            updatedAtUtcMillis: 4000,
            completedAtUtcMillis: null,
          ),
          newLog: _buildLog(
            id: 'log-3',
            dailyTaskId: 'task-1',
            loggedLocalDate: d1,
            eventType: ActivityLogEventType.reverted,
            actualQuantity: 0.0,
            supersedesLogId: 'log-2',
            occurredAt: 4000,
          ),
        );

        final currentTask = await repository.getTaskById('task-1');
        expect(currentTask?.status, DailyTaskStatus.notStarted);
        expect(currentTask?.completedAtUtcMillis, isNull);

        final taskLogs = await repository.getActivityLogsForTask('task-1');
        expect(taskLogs.map((l) => l.id), ['log-3', 'log-2', 'log-1']);
        expect(taskLogs.where((l) => l.isCurrent).map((l) => l.id), ['log-3']);
        expect(taskLogs.first.supersedesLogId, 'log-2');

        // Verify transaction atomicity: CHECK constraint failure on log rolls back task update.
        await expectLater(
          repository.recordActivityAndTransitionTask(
            updatedTask: currentTask!.copyWith(
              status: DailyTaskStatus.completed,
              updatedAtUtcMillis: 5000,
              completedAtUtcMillis: 5000,
            ),
            newLog: _buildLog(
              id: 'log-invalid-qty',
              dailyTaskId: 'task-1',
              loggedLocalDate: d1,
              eventType: ActivityLogEventType.completed,
              actualQuantity: -1.0, // violates CHECK (actual_quantity >= 0)
              occurredAt: 5000,
            ),
          ),
          throwsA(isA<SqliteException>()),
        );

        final afterRollback = await repository.getTaskById('task-1');
        expect(afterRollback?.status, DailyTaskStatus.notStarted);
        final logsAfterRollback = await repository.getActivityLogsForTask(
          'task-1',
        );
        expect(logsAfterRollback, hasLength(3));
      },
    );

    test('paginates activity history queries within bounded ranges', () async {
      final d1 = const LocalDate(2026, 6, 15);
      final d2 = const LocalDate(2026, 6, 16);
      final d3 = const LocalDate(2026, 6, 17);

      for (final (id, date, time) in [
        ('t1', d1, 1000),
        ('t2', d2, 2000),
        ('t3', d3, 3000),
      ]) {
        await repository.recordActivityAndTransitionTask(
          updatedTask: _buildTask(
            id: id,
            localDate: date,
            status: DailyTaskStatus.completed,
          ),
          newLog: _buildLog(
            id: 'log-$id',
            dailyTaskId: id,
            loggedLocalDate: date,
            eventType: ActivityLogEventType.completed,
            occurredAt: time,
          ),
        );
      }

      expect(
        () => repository.getActivityHistoryForSource(
          sourceType: ActivitySourceType.resolution,
          sourceId: 'res-1',
          range: BoundedDateRange(fromDate: d1, toDateInclusive: d3),
          limit: 0,
        ),
        throwsA(isA<DomainValidationException>()),
      );

      final page1 = await repository.getActivityHistoryForSource(
        sourceType: ActivitySourceType.resolution,
        sourceId: 'res-1',
        range: BoundedDateRange(fromDate: d1, toDateInclusive: d3),
        limit: 2,
        offset: 0,
      );
      expect(page1.map((l) => l.id), ['log-t3', 'log-t2']);

      final page2 = await repository.getActivityHistoryForSource(
        sourceType: ActivitySourceType.resolution,
        sourceId: 'res-1',
        range: BoundedDateRange(fromDate: d1, toDateInclusive: d3),
        limit: 2,
        offset: 2,
      );
      expect(page2.map((l) => l.id), ['log-t1']);
    });

    test(
      'Phase 5.1.1 idempotently upserts by sourceKey preserving ID, slots, and historical logs',
      () async {
        const d1 = LocalDate(2026, 6, 15);
        final original = _buildTask(
          id: 'orig-task-1',
          localDate: d1,
          titleSnapshot: 'Initial Snapshot',
          createdAt: 1000,
          updatedAt: 1000,
        );

        final firstOutcome = await repository.upsertTaskBySourceKey(original);
        expect(firstOutcome.inserted, isTrue);
        expect(firstOutcome.task.id, 'orig-task-1');

        // Repeated logical task with a different candidate UUID preserves original ID.
        final secondOutcome = await repository.upsertTaskBySourceKey(
          _buildTask(
            id: 'new-generated-uuid',
            localDate: d1,
            titleSnapshot: 'Updated Snapshot',
            createdAt: 5000,
            updatedAt: 5000,
          ),
        );
        expect(secondOutcome.inserted, isFalse);
        expect(secondOutcome.updated, isTrue);
        expect(secondOutcome.task.id, 'orig-task-1');
        expect(secondOutcome.task.createdAtUtcMillis, 1000);
        expect(secondOutcome.task.titleSnapshot, 'Updated Snapshot');

        // Different slotIndex & different sourceType on same date create distinct rows.
        final slot1Outcome = await repository.upsertTaskBySourceKey(
          _buildTask(id: 'slot-1', localDate: d1, slotIndex: 1),
        );
        final habitOutcome = await repository.upsertTaskBySourceKey(
          _buildTask(
            id: 'habit-same-id',
            sourceType: ActivitySourceType.habit,
            sourceId: 'res-1',
            localDate: d1,
          ),
        );
        expect(slot1Outcome.inserted, isTrue);
        expect(habitOutcome.inserted, isTrue);
        expect(await repository.getTasksForDate(d1), hasLength(3));

        // Batch containing duplicate logical identities & a completed task.
        await repository.recordActivityAndTransitionTask(
          updatedTask: secondOutcome.task.copyWith(
            status: DailyTaskStatus.completed,
            updatedAtUtcMillis: 6000,
            completedAtUtcMillis: 6000,
          ),
          newLog: _buildLog(
            id: 'log-completed',
            dailyTaskId: 'orig-task-1',
            loggedLocalDate: d1,
            eventType: ActivityLogEventType.completed,
            occurredAt: 6000,
          ),
        );

        final batchResult = await repository.ensureTasksIdempotently([
          // Existing completed task with a new candidate ID must stay completed & untouched.
          _buildTask(
            id: 'batch-dup-id',
            localDate: d1,
            titleSnapshot: 'Should Not Clobber',
          ),
          // New logical slot appearing twice in same batch -> deduplicated deterministically.
          _buildTask(
            id: 'batch-new-1',
            localDate: const LocalDate(2026, 6, 16),
            titleSnapshot: 'First In Batch Wins',
          ),
          _buildTask(
            id: 'batch-new-1-dup',
            localDate: const LocalDate(2026, 6, 16),
            titleSnapshot: 'Duplicate Candidate',
          ),
        ]);

        expect(batchResult.insertedCount, 1);
        expect(batchResult.preservedCount, 1);
        expect(batchResult.updatedCount, 0);

        final preservedTask = await repository.getTaskById('orig-task-1');
        expect(preservedTask?.status, DailyTaskStatus.completed);
        expect(preservedTask?.titleSnapshot, 'Updated Snapshot');
        expect(
          await repository.getActivityLogsForTask('orig-task-1'),
          hasLength(1),
        );

        // Batch rollback on DB failure leaves none of the partial inserts committed.
        await expectLater(
          repository.ensureTasksIdempotently([
            _buildTask(
              id: 'batch-rollback-ok',
              localDate: const LocalDate(2026, 6, 18),
            ),
            const DailyTask(
              id: 'batch-rollback-bad-qty',
              sourceType: ActivitySourceType.resolution,
              sourceId: 'res-1',
              localDate: LocalDate(2026, 6, 19),
              titleSnapshot: 'Invalid Quantity',
              plannedQuantity: -5, // violates CHECK (planned_quantity > 0)
              status: DailyTaskStatus.notStarted,
              timezone: 'Asia/Kolkata',
              createdAtUtcMillis: 1000,
              updatedAtUtcMillis: 1000,
            ),
          ]),
          throwsA(isA<SqliteException>()),
        );
        expect(await repository.getTaskById('batch-rollback-ok'), isNull);
      },
    );

    test(
      'Phase 5.1.1 cancels future unfinished tasks, preserves completed & logs, and queries overdue bounds',
      () async {
        const dPast = LocalDate(2026, 6, 10);
        const dPastDone = LocalDate(2026, 6, 11);
        const dToday = LocalDate(2026, 6, 15);
        const dFutureDone = LocalDate(2026, 6, 16);
        const dFutureOpen = LocalDate(2026, 6, 17);
        const dFutureReverted = LocalDate(2026, 6, 18);

        await repository.ensureTasksIdempotently([
          _buildTask(id: 'past-open', localDate: dPast, createdAt: 100),
          _buildTask(
            id: 'past-done',
            localDate: dPastDone,
            status: DailyTaskStatus.completed,
            completedAt: 200,
          ),
          _buildTask(
            id: 'today-in-prog',
            localDate: dToday,
            status: DailyTaskStatus.inProgress,
          ),
          _buildTask(
            id: 'future-done',
            localDate: dFutureDone,
            status: DailyTaskStatus.completed,
            completedAt: 300,
          ),
          _buildTask(id: 'future-open', localDate: dFutureOpen),
          _buildTask(id: 'future-reverted', localDate: dFutureReverted),
        ]);

        // Add ActivityLog history on future-reverted task before cancelling it.
        await repository.recordActivityAndTransitionTask(
          updatedTask: _buildTask(
            id: 'future-reverted',
            localDate: dFutureReverted,
            status: DailyTaskStatus.completed,
            completedAt: 400,
          ),
          newLog: _buildLog(
            id: 'log-fr-1',
            dailyTaskId: 'future-reverted',
            loggedLocalDate: dFutureReverted,
            eventType: ActivityLogEventType.completed,
            occurredAt: 400,
          ),
        );
        await repository.recordActivityAndTransitionTask(
          updatedTask: _buildTask(
            id: 'future-reverted',
            localDate: dFutureReverted,
            status: DailyTaskStatus.notStarted,
          ),
          newLog: _buildLog(
            id: 'log-fr-2',
            dailyTaskId: 'future-reverted',
            loggedLocalDate: dFutureReverted,
            eventType: ActivityLogEventType.reverted,
            supersedesLogId: 'log-fr-1',
            occurredAt: 500,
          ),
        );

        // Overdue query strictly before dToday returns only past-open without mutating it.
        final overdue = await repository.getOverdueUnfinishedTasks(
          beforeDate: dToday,
        );
        expect(overdue.map((t) => t.id), ['past-open']);
        expect(
          (await repository.getTaskById('past-open'))?.status,
          DailyTaskStatus.notStarted,
        );

        // Cancel unfinished tasks >= dToday for res-1.
        final cancelledCount = await repository.cancelUnfinishedFutureTasks(
          sourceType: ActivitySourceType.resolution,
          sourceId: 'res-1',
          fromDate: dToday,
          nowUtcMillis: 9000,
        );
        expect(
          cancelledCount,
          3,
        ); // today-in-prog, future-open, future-reverted
        expect(
          await repository.cancelUnfinishedFutureTasks(
            sourceType: ActivitySourceType.resolution,
            sourceId: 'res-1',
            fromDate: dToday,
            nowUtcMillis: 9001,
          ),
          0,
        );

        // Completed historical & completed future tasks preserved; past-open preserved.
        expect(await repository.getTaskById('past-open'), isNotNull);
        expect(await repository.getTaskById('past-done'), isNotNull);
        expect(await repository.getTaskById('future-done'), isNotNull);
        // Cancelled tasks disappear from active queries while preserving ActivityLogs.
        expect(await repository.getTaskById('future-open'), isNull);
        expect(await repository.getTaskById('future-reverted'), isNull);
        expect(
          await repository.getActivityLogsForTask('future-reverted'),
          hasLength(2),
        );

        // Rejects self-reference or nonexistent supersedesLogId.
        await expectLater(
          repository.recordActivityAndTransitionTask(
            updatedTask: _buildTask(
              id: 'past-open',
              localDate: dPast,
              status: DailyTaskStatus.completed,
            ),
            newLog: _buildLog(
              id: 'self-log',
              dailyTaskId: 'past-open',
              loggedLocalDate: dPast,
              eventType: ActivityLogEventType.completed,
              supersedesLogId: 'self-log',
            ),
          ),
          throwsA(isA<DomainValidationException>()),
        );
        await expectLater(
          repository.recordActivityAndTransitionTask(
            updatedTask: _buildTask(
              id: 'past-open',
              localDate: dPast,
              status: DailyTaskStatus.completed,
            ),
            newLog: _buildLog(
              id: 'orphan-log',
              dailyTaskId: 'past-open',
              loggedLocalDate: dPast,
              eventType: ActivityLogEventType.completed,
              supersedesLogId: 'missing-parent-log',
            ),
          ),
          throwsA(isA<DomainValidationException>()),
        );
      },
    );
  });
}
