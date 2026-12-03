import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/resolutions/data/datasources/resolution_local_datasource.dart';
import 'package:resolution_assistant/features/resolutions/data/repositories/drift_resolution_repository.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_audit_event.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_milestone.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_schedule.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/target_progress_entry.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

void main() {
  late AppDatabase db;
  late DriftResolutionRepository repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = DriftResolutionRepository(ResolutionLocalDataSource(db));
  });

  tearDown(() async {
    await db.close();
  });

  Resolution buildActiveResolution({
    String id = 'res-1',
    ResolutionStatus status = ResolutionStatus.active,
  }) {
    return Resolution(
      id: id,
      title: 'Learn Flutter in 90 days',
      category: ResolutionCategory.education,
      priority: ResolutionPriority.high,
      status: status,
      startDate: const LocalDate(2026, 12, 1),
      endDate: const LocalDate(2027, 2, 28),
      firstActivatedLocalDate: const LocalDate(2026, 12, 1),
      timezone: 'Asia/Kolkata',
      targetValue: 60.0,
      targetUnit: 'hours',
      createdAtUtcMillis: 1000,
      updatedAtUtcMillis: 1000,
    );
  }

  group('DriftResolutionRepository', () {
    test(
      'persists resolution with schedule, milestones, and audit event',
      () async {
        final resolution = buildActiveResolution();
        const schedule = ResolutionSchedule(
          id: 'sched-1',
          resolutionId: 'res-1',
          recurrenceType: RecurrenceType.daily,
          selectedDaysMask: 127,
          expectedDurationMinutes: 60,
          effectiveFrom: LocalDate(2026, 12, 1),
          createdAtUtcMillis: 1000,
        );
        const milestone = ResolutionMilestone(
          id: 'ms-1',
          resolutionId: 'res-1',
          title: 'Dart fundamentals',
          sequence: 0,
          createdAtUtcMillis: 1000,
        );
        const audit = ResolutionAuditEvent(
          id: 'evt-1',
          resolutionId: 'res-1',
          eventType: AuditEventType.created,
          toStatus: ResolutionStatus.active,
          occurredAtUtcMillis: 1000,
        );

        await repository.saveResolution(
          resolution: resolution,
          initialSchedule: schedule,
          milestones: const [milestone],
          auditEvent: audit,
        );

        final loaded = await repository.getById('res-1');
        expect(loaded, isNotNull);
        expect(loaded!.title, 'Learn Flutter in 90 days');
        expect(loaded.priority, ResolutionPriority.high);

        final currentSchedule = await repository.getCurrentSchedule('res-1');
        expect(currentSchedule?.expectedDurationMinutes, 60);

        final milestones = await repository.getMilestones('res-1');
        expect(milestones.length, 1);
        expect(milestones.first.title, 'Dart fundamentals');

        final events = await repository.getAuditEvents('res-1');
        expect(events.length, 1);
        expect(events.first.eventType, AuditEventType.created);
      },
    );

    test(
      'atomically records and clamps achievedValue from target progress logs',
      () async {
        await repository.saveResolution(resolution: buildActiveResolution());

        final afterFirst = await repository.recordTargetProgress(
          const TargetProgressEntry(
            id: 'tp-1',
            resolutionId: 'res-1',
            deltaValue: 5.5,
            sourceType: ProgressSourceType.manual,
            loggedLocalDate: LocalDate(2026, 12, 2),
            createdAtUtcMillis: 2000,
          ),
        );
        expect(afterFirst, 5.5);

        final afterReversal = await repository.recordTargetProgress(
          const TargetProgressEntry(
            id: 'tp-2',
            resolutionId: 'res-1',
            deltaValue: -10.0,
            sourceType: ProgressSourceType.adjustment,
            loggedLocalDate: LocalDate(2026, 12, 2),
            createdAtUtcMillis: 3000,
          ),
        );
        expect(afterReversal, 0.0);

        final updated = await repository.getById('res-1');
        expect(updated?.achievedValue, 0.0);
      },
    );

    test(
      'BR-20: rejects hardDelete for active resolution, allows draft/archived',
      () async {
        await repository.saveResolution(resolution: buildActiveResolution());

        await expectLater(
          repository.hardDelete('res-1'),
          throwsA(isA<InvalidLifecycleTransitionException>()),
        );

        await repository.saveResolution(
          resolution: const Resolution(
            id: 'res-draft',
            title: 'Temporary Draft',
            status: ResolutionStatus.draft,
            timezone: 'Asia/Kolkata',
            createdAtUtcMillis: 1000,
            updatedAtUtcMillis: 1000,
          ),
        );
        await repository.hardDelete('res-draft');
        expect(await repository.getById('res-draft'), isNull);

        await repository.saveResolution(
          resolution: buildActiveResolution(
            id: 'res-arch-del',
            status: ResolutionStatus.archived,
          ),
          milestones: const [
            ResolutionMilestone(
              id: 'ms-arch',
              resolutionId: 'res-arch-del',
              title: 'Child milestone',
              sequence: 0,
              createdAtUtcMillis: 1000,
            ),
          ],
        );
        await repository.hardDelete('res-arch-del');
        expect(await repository.getById('res-arch-del'), isNull);
        expect(await repository.getMilestones('res-arch-del'), isEmpty);
      },
    );
  });
}
