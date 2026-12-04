import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/resolutions/data/datasources/resolution_local_datasource.dart';
import 'package:resolution_assistant/features/resolutions/data/repositories/drift_resolution_repository.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_audit_event.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_pause_record.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_schedule.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/target_progress_entry.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';
import 'package:resolution_assistant/features/resolutions/domain/ports/daily_schedule_sync_port.dart';
import 'package:resolution_assistant/features/resolutions/domain/ports/resolution_reminder_port.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/activate_resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/archive_resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/close_not_achieved.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/complete_resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/create_or_save_draft.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/edit_resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/extend_deadline.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/pause_resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/record_target_progress.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/resume_resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/unarchive_resolution.dart';

final class _FakeAppClock implements AppClock {
  _FakeAppClock({required this.utcNow, required this.localToday});

  DateTime utcNow;
  LocalDate localToday;
  String timezone = 'Asia/Kolkata';

  void setDate(LocalDate date) {
    localToday = date;
    utcNow = DateTime.utc(date.year, date.month, date.day, 9, 0);
  }

  @override
  DateTime nowUtc() => utcNow;

  @override
  LocalDate todayLocal() => localToday;

  @override
  String currentTimezoneName() => timezone;
}

final class _SpyScheduleSyncPort implements DailyScheduleSyncPort {
  final List<({String resolutionId, LocalDate from, LocalDate to})> syncCalls =
      [];
  final List<({String resolutionId, LocalDate fromDate})> cancelCalls = [];

  @override
  Future<void> syncTasksForResolution({
    required Resolution resolution,
    required ResolutionSchedule schedule,
    required LocalDate fromDate,
    required LocalDate toDateInclusive,
  }) async {
    syncCalls.add((
      resolutionId: resolution.id,
      from: fromDate,
      to: toDateInclusive,
    ));
  }

  @override
  Future<void> cancelFutureTasks({
    required String resolutionId,
    required LocalDate fromDate,
  }) async {
    cancelCalls.add((resolutionId: resolutionId, fromDate: fromDate));
  }

  @override
  Future<List<ActivityLogSummary>> getActivityHistory(
    String resolutionId, {
    LocalDate? fromDate,
    LocalDate? toDateInclusive,
    int limit = 500,
  }) async => const [];
}

final class _SpyReminderPort implements ResolutionReminderPort {
  final List<String> rescheduledIds = [];
  final List<String> cancelledIds = [];
  final List<({String resolutionId, DateTime triggerAtUtc})> resumeNudges = [];

  @override
  Future<void> rescheduleRemindersForResolution({
    required Resolution resolution,
    ResolutionSchedule? schedule,
  }) async {
    rescheduledIds.add(resolution.id);
  }

  @override
  Future<void> scheduleResumeNudge({
    required String resolutionId,
    required DateTime triggerAtUtc,
  }) async {
    resumeNudges.add((resolutionId: resolutionId, triggerAtUtc: triggerAtUtc));
  }

  @override
  Future<void> cancelAllReminders(String resolutionId) async {
    cancelledIds.add(resolutionId);
  }
}

void main() {
  late AppDatabase db;
  late DriftResolutionRepository repository;
  late _FakeAppClock clock;
  late _SpyScheduleSyncPort scheduleSyncPort;
  late _SpyReminderPort reminderPort;
  late int idCounter;

  late CreateOrSaveDraft createOrSaveDraft;
  late ActivateResolution activateResolution;
  late EditResolution editResolution;
  late PauseResolution pauseResolution;
  late ResumeResolution resumeResolution;
  late ExtendDeadline extendDeadline;
  late CompleteResolution completeResolution;
  late CloseNotAchieved closeNotAchieved;
  late ArchiveResolution archiveResolution;
  late UnarchiveResolution unarchiveResolution;
  late RecordTargetProgress recordTargetProgress;

  String nextId() => 'id-${++idCounter}';

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = DriftResolutionRepository(ResolutionLocalDataSource(db));
    clock = _FakeAppClock(
      utcNow: DateTime.utc(2026, 12, 2, 9, 0),
      localToday: const LocalDate(2026, 12, 2),
    );
    scheduleSyncPort = _SpyScheduleSyncPort();
    reminderPort = _SpyReminderPort();
    idCounter = 0;

    createOrSaveDraft = CreateOrSaveDraft(
      repository: repository,
      scheduleSyncPort: scheduleSyncPort,
      reminderPort: reminderPort,
      clock: clock,
      idGenerator: nextId,
    );
    activateResolution = ActivateResolution(
      repository: repository,
      scheduleSyncPort: scheduleSyncPort,
      reminderPort: reminderPort,
      clock: clock,
      idGenerator: nextId,
    );
    editResolution = EditResolution(
      repository: repository,
      scheduleSyncPort: scheduleSyncPort,
      reminderPort: reminderPort,
      clock: clock,
      idGenerator: nextId,
    );
    pauseResolution = PauseResolution(
      repository: repository,
      scheduleSyncPort: scheduleSyncPort,
      reminderPort: reminderPort,
      clock: clock,
      idGenerator: nextId,
    );
    resumeResolution = ResumeResolution(
      repository: repository,
      scheduleSyncPort: scheduleSyncPort,
      reminderPort: reminderPort,
      clock: clock,
      idGenerator: nextId,
    );
    extendDeadline = ExtendDeadline(
      repository: repository,
      scheduleSyncPort: scheduleSyncPort,
      reminderPort: reminderPort,
      clock: clock,
      idGenerator: nextId,
    );
    completeResolution = CompleteResolution(
      repository: repository,
      scheduleSyncPort: scheduleSyncPort,
      reminderPort: reminderPort,
      clock: clock,
      idGenerator: nextId,
    );
    closeNotAchieved = CloseNotAchieved(
      repository: repository,
      scheduleSyncPort: scheduleSyncPort,
      reminderPort: reminderPort,
      clock: clock,
      idGenerator: nextId,
    );
    archiveResolution = ArchiveResolution(
      repository: repository,
      scheduleSyncPort: scheduleSyncPort,
      reminderPort: reminderPort,
      clock: clock,
      idGenerator: nextId,
    );
    unarchiveResolution = UnarchiveResolution(
      repository: repository,
      clock: clock,
      idGenerator: nextId,
    );
    recordTargetProgress = RecordTargetProgress(
      repository: repository,
      clock: clock,
      idGenerator: nextId,
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('CreateOrSaveDraft & ActivateResolution', () {
    test(
      'saves Draft with title only and activates after completion (BR-01)',
      () async {
        final draft = await createOrSaveDraft(
          const CreateResolutionCommand(id: 'res-draft', title: 'Write a book'),
        );

        expect(draft.status, ResolutionStatus.draft);
        expect(scheduleSyncPort.syncCalls, isEmpty);
        expect(reminderPort.rescheduledIds, isEmpty);

        await expectLater(
          activateResolution('res-draft'),
          throwsA(isA<DomainValidationException>()),
        );

        await editResolution(
          const EditResolutionCommand(
            resolutionId: 'res-draft',
            category: ResolutionCategory.personalDevelopment,
          ),
        );
        final activated = await activateResolution('res-draft');
        expect(activated.status, ResolutionStatus.active);
        expect(activated.firstActivatedLocalDate, const LocalDate(2026, 12, 2));
        expect(reminderPort.rescheduledIds, contains('res-draft'));
      },
    );

    test(
      'Edge Case #1 & #2: past and future startDate schedule boundaries',
      () async {
        // Past start date (Nov 25), today is Dec 2 -> sync starts at Dec 2 (no backfill).
        await createOrSaveDraft(
          const CreateResolutionCommand(
            id: 'res-past',
            title: 'Past Start',
            category: ResolutionCategory.healthFitness,
            startDate: LocalDate(2026, 11, 25),
            presetDurationDays: 30,
            schedule: ScheduleInput(
              recurrenceType: RecurrenceType.daily,
              selectedDaysMask: ResolutionSchedule.allDaysMask,
            ),
            activateImmediately: true,
          ),
        );

        expect(
          scheduleSyncPort.syncCalls.last.from,
          const LocalDate(2026, 12, 2),
        );

        // Future start date (Dec 10) -> sync starts at Dec 10.
        await createOrSaveDraft(
          const CreateResolutionCommand(
            id: 'res-future',
            title: 'Future Start',
            category: ResolutionCategory.education,
            startDate: LocalDate(2026, 12, 10),
            presetDurationDays: 30,
            schedule: ScheduleInput(
              recurrenceType: RecurrenceType.daily,
              selectedDaysMask: ResolutionSchedule.allDaysMask,
            ),
            activateImmediately: true,
          ),
        );

        expect(
          scheduleSyncPort.syncCalls.last.from,
          const LocalDate(2026, 12, 10),
        );
      },
    );
  });

  group('EditResolution & Schedule Versioning', () {
    test(
      'versions schedules across days and handles same-day double edit (BR-18)',
      () async {
        await createOrSaveDraft(
          const CreateResolutionCommand(
            id: 'res-sched',
            title: 'Study Dart',
            category: ResolutionCategory.education,
            startDate: LocalDate(2026, 12, 2),
            presetDurationDays: 60,
            targetValue: 20,
            targetUnit: 'hours',
            schedule: ScheduleInput(
              recurrenceType: RecurrenceType.daily,
              selectedDaysMask: ResolutionSchedule.allDaysMask,
            ),
            activateImmediately: true,
          ),
        );

        await recordTargetProgress.logManual(
          resolutionId: 'res-sched',
          deltaValue: 8.0,
        );

        // Edit target mid-flight (BR-11): achievedValue stays 8.0.
        final afterTargetEdit = await editResolution(
          const EditResolutionCommand(
            resolutionId: 'res-sched',
            targetValue: 40,
          ),
        );
        expect(afterTargetEdit.achievedValue, 8.0);
        expect(afterTargetEdit.targetValue, 40.0);

        // Move forward to Dec 10 and change schedule.
        clock.setDate(const LocalDate(2026, 12, 10));
        await editResolution(
          const EditResolutionCommand(
            resolutionId: 'res-sched',
            schedule: ScheduleInput(
              recurrenceType: RecurrenceType.selectedWeekdays,
              selectedDaysMask:
                  ResolutionSchedule.mondayMask |
                  ResolutionSchedule.wednesdayMask,
            ),
          ),
        );

        // Same-day second edit replaces Dec 10 open schedule cleanly without SQLite CHECK failure.
        await editResolution(
          const EditResolutionCommand(
            resolutionId: 'res-sched',
            schedule: ScheduleInput(
              recurrenceType: RecurrenceType.selectedWeekdays,
              selectedDaysMask: ResolutionSchedule.fridayMask,
            ),
          ),
        );

        final schedules = await repository.getSchedules('res-sched');
        expect(schedules.length, 2);
        expect(schedules[0].effectiveFrom, const LocalDate(2026, 12, 2));
        expect(schedules[0].effectiveTo, const LocalDate(2026, 12, 9));
        expect(schedules[1].effectiveFrom, const LocalDate(2026, 12, 10));
        expect(schedules[1].effectiveTo, isNull);
        expect(schedules[1].selectedDaysMask, ResolutionSchedule.fridayMask);
      },
    );

    test(
      'Edge Case #3: shortening endDate cancels tasks past new endDate',
      () async {
        await createOrSaveDraft(
          const CreateResolutionCommand(
            id: 'res-shorten',
            title: 'Shorten Goal',
            category: ResolutionCategory.career,
            startDate: LocalDate(2026, 12, 1),
            endDate: LocalDate(2026, 12, 30),
            schedule: ScheduleInput(
              recurrenceType: RecurrenceType.daily,
              selectedDaysMask: ResolutionSchedule.allDaysMask,
            ),
            activateImmediately: true,
          ),
        );

        await editResolution(
          const EditResolutionCommand(
            resolutionId: 'res-shorten',
            endDate: LocalDate(2026, 12, 10),
          ),
        );

        expect(scheduleSyncPort.cancelCalls.last, (
          resolutionId: 'res-shorten',
          fromDate: const LocalDate(2026, 12, 11),
        ));
      },
    );
  });

  group('Pause, Resume & ExtendDeadline', () {
    test(
      'pauses, shifts deadline on resume, and handles Edge Case #5',
      () async {
        await createOrSaveDraft(
          const CreateResolutionCommand(
            id: 'res-pause',
            title: 'Fitness 30',
            category: ResolutionCategory.healthFitness,
            startDate: LocalDate(2026, 12, 1),
            endDate: LocalDate(2026, 12, 10),
            schedule: ScheduleInput(
              recurrenceType: RecurrenceType.daily,
              selectedDaysMask: ResolutionSchedule.allDaysMask,
            ),
            activateImmediately: true,
          ),
        );

        clock.setDate(const LocalDate(2026, 12, 4));
        final nudgeTime = DateTime.utc(
          2026,
          12,
          7,
          8,
          0,
        ).millisecondsSinceEpoch;
        final paused = await pauseResolution(
          PauseResolutionCommand(
            resolutionId: 'res-pause',
            pausePolicy: PausePolicy.extendDeadline,
            reason: 'Travel',
            resumeNudgeAtUtcMillis: nudgeTime,
          ),
        );

        expect(paused.status, ResolutionStatus.paused);
        expect(reminderPort.cancelledIds, contains('res-pause'));
        expect(reminderPort.resumeNudges.length, 1);

        clock.setDate(const LocalDate(2026, 12, 7));
        final resumed = await resumeResolution(
          const ResumeResolutionCommand(resolutionId: 'res-pause'),
        );

        expect(resumed.status, ResolutionStatus.active);
        // Paused Dec 4..Dec 7 (3 days) shifts Dec 10 -> Dec 13.
        expect(resumed.endDate, const LocalDate(2026, 12, 13));

        // Now pause with keepDeadline and resume AFTER Dec 13 (Edge Case #5).
        clock.setDate(const LocalDate(2026, 12, 10));
        await pauseResolution(
          const PauseResolutionCommand(
            resolutionId: 'res-pause',
            pausePolicy: PausePolicy.keepDeadline,
          ),
        );

        clock.setDate(const LocalDate(2026, 12, 20));
        await expectLater(
          resumeResolution(
            const ResumeResolutionCommand(resolutionId: 'res-pause'),
          ),
          throwsA(isA<DomainValidationException>()),
        );

        final resumedOngoing = await resumeResolution(
          const ResumeResolutionCommand(
            resolutionId: 'res-pause',
            convertToOngoing: true,
          ),
        );
        expect(resumedOngoing.status, ResolutionStatus.active);
        expect(resumedOngoing.endDate, isNull);

        // Edge Case #11: timezone change updates resolution timezone on resume.
        clock.timezone = 'America/New_York';
        await pauseResolution(
          const PauseResolutionCommand(resolutionId: 'res-pause'),
        );
        final resumedInNewTz = await resumeResolution(
          const ResumeResolutionCommand(resolutionId: 'res-pause'),
        );
        expect(resumedInNewTz.timezone, 'America/New_York');
      },
    );

    test(
      'ExtendDeadline extends deadline without resetting startDate or progress',
      () async {
        await createOrSaveDraft(
          const CreateResolutionCommand(
            id: 'res-ext',
            title: 'Exam Prep',
            category: ResolutionCategory.education,
            startDate: LocalDate(2026, 12, 1),
            endDate: LocalDate(2026, 12, 20),
            targetValue: 100,
            targetUnit: 'topics',
            activateImmediately: true,
          ),
        );
        await recordTargetProgress.logManual(
          resolutionId: 'res-ext',
          deltaValue: 45,
        );

        final extended = await extendDeadline(
          const ExtendDeadlineCommand(
            resolutionId: 'res-ext',
            newEndDate: LocalDate(2027, 1, 15),
            reason: 'Added practice tests',
          ),
        );

        expect(extended.startDate, const LocalDate(2026, 12, 1));
        expect(extended.endDate, const LocalDate(2027, 1, 15));
        expect(extended.achievedValue, 45);
        final events = await repository.getAuditEvents('res-ext');
        expect(
          events.any((e) => e.eventType == AuditEventType.deadlineExtended),
          isTrue,
        );
      },
    );
  });

  group('Complete, CloseNotAchieved, Archive & Unarchive', () {
    test(
      'enforces BR-19 confirmation, closes open pause, and preserves history',
      () async {
        await createOrSaveDraft(
          const CreateResolutionCommand(
            id: 'res-term',
            title: 'Build Portfolio',
            category: ResolutionCategory.career,
            startDate: LocalDate(2026, 12, 1),
            endDate: LocalDate(2026, 12, 31),
            activateImmediately: true,
          ),
        );

        await pauseResolution(
          const PauseResolutionCommand(resolutionId: 'res-term'),
        );

        await expectLater(
          completeResolution(resolutionId: 'res-term', confirmedByUser: false),
          throwsA(isA<DomainValidationException>()),
        );

        final completed = await completeResolution(
          resolutionId: 'res-term',
          confirmedByUser: true,
        );
        expect(completed.status, ResolutionStatus.completed);
        expect(await repository.getOpenPause('res-term'), isNull);
        expect(reminderPort.cancelledIds, contains('res-term'));

        // Archive and unarchive back to completed.
        final archived = await archiveResolution('res-term');
        expect(archived.status, ResolutionStatus.archived);
        expect(archived.preArchiveStatus, ResolutionStatus.completed);

        final unarchived = await unarchiveResolution('res-term');
        expect(unarchived.status, ResolutionStatus.completed);
      },
    );

    test(
      'CloseNotAchieved and Archive->Unarchive from Active restores to Paused',
      () async {
        await createOrSaveDraft(
          const CreateResolutionCommand(
            id: 'res-arch',
            title: 'Save Money',
            category: ResolutionCategory.finance,
            startDate: LocalDate(2026, 12, 1),
            endDate: LocalDate(2026, 12, 31),
            activateImmediately: true,
          ),
        );

        // Edge Case #10: Archive active resolution stops tasks/reminders, restores to Paused.
        final archived = await archiveResolution('res-arch');
        expect(archived.status, ResolutionStatus.archived);
        expect(scheduleSyncPort.cancelCalls.last.resolutionId, 'res-arch');

        final restored = await unarchiveResolution('res-arch');
        expect(restored.status, ResolutionStatus.paused);

        final closed = await closeNotAchieved(
          resolutionId: 'res-arch',
          closureReason: 'Priorities changed',
        );
        expect(closed.status, ResolutionStatus.notAchieved);
        expect(closed.closureReason, 'Priorities changed');
        expect(await repository.getById('res-arch'), isNotNull);
      },
    );
  });

  group('Target Progress History & Reversal', () {
    test(
      'records, updates activity-linked progress, and reverses manual entries safely',
      () async {
        await createOrSaveDraft(
          const CreateResolutionCommand(
            id: 'res-prog',
            title: 'Run 100 km',
            category: ResolutionCategory.healthFitness,
            startDate: LocalDate(2026, 12, 1),
            targetValue: 100,
            targetUnit: 'km',
            activateImmediately: true,
          ),
        );

        // Activity completion (+5), partial update (+3), undo (0), re-complete (+5).
        expect(
          await recordTargetProgress.syncFromActivity(
            resolutionId: 'res-prog',
            activityLogId: 'act-1',
            deltaValue: 5.0,
            loggedLocalDate: const LocalDate(2026, 12, 2),
          ),
          5.0,
        );
        expect(
          await recordTargetProgress.syncFromActivity(
            resolutionId: 'res-prog',
            activityLogId: 'act-1',
            deltaValue: 3.0,
            loggedLocalDate: const LocalDate(2026, 12, 2),
          ),
          3.0,
        );
        expect(
          await recordTargetProgress.syncFromActivity(
            resolutionId: 'res-prog',
            activityLogId: 'act-1',
            deltaValue: 0.0,
            loggedLocalDate: const LocalDate(2026, 12, 2),
            note: 'Undone',
          ),
          0.0,
        );
        expect(
          await recordTargetProgress.syncFromActivity(
            resolutionId: 'res-prog',
            activityLogId: 'act-1',
            deltaValue: 5.0,
            loggedLocalDate: const LocalDate(2026, 12, 2),
          ),
          5.0,
        );

        // Manual entry (+12) -> total 17, then reverse manual entry -> total 5.
        expect(
          await recordTargetProgress.logManual(
            resolutionId: 'res-prog',
            deltaValue: 12.0,
            note: 'Weekend long run',
          ),
          17.0,
        );

        final logs = await repository.getTargetProgressLogs('res-prog');
        final manualEntry = logs.firstWhere(
          (e) => e.sourceType == ProgressSourceType.manual,
        );

        expect(
          await recordTargetProgress.reverseEntry(
            entryId: manualEntry.id,
            note: 'Typo',
          ),
          5.0,
        );

        // Double-reversal is rejected.
        await expectLater(
          recordTargetProgress.reverseEntry(entryId: manualEntry.id),
          throwsA(isA<DomainValidationException>()),
        );

        // Historical logs remain preserved.
        final afterLogs = await repository.getTargetProgressLogs('res-prog');
        expect(afterLogs.length, 3);
      },
    );
  });
}
