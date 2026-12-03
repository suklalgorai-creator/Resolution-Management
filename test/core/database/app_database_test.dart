import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('AppDatabase schema & constraints', () {
    test('enforces PRAGMA foreign_keys = ON', () async {
      final result = await db.customSelect('PRAGMA foreign_keys;').getSingle();
      expect(result.read<int>('foreign_keys'), 1);
    });

    test(
      'BR-01: allows draft with title only, rejects active without category/startDate',
      () async {
        await db
            .into(db.resolutions)
            .insert(
              ResolutionsCompanion.insert(
                id: 'res-draft-1',
                title: 'Learn Flutter',
                status: 'draft',
                timezone: 'Asia/Kolkata',
                createdAt: 1000,
                updatedAt: 1000,
              ),
            );

        expect(
          () => db
              .into(db.resolutions)
              .insert(
                ResolutionsCompanion.insert(
                  id: 'res-active-invalid',
                  title: 'Missing Category',
                  status: 'active',
                  timezone: 'Asia/Kolkata',
                  createdAt: 1000,
                  updatedAt: 1000,
                ),
              ),
          throwsA(isA<SqliteException>()),
        );
      },
    );

    test('BR-02: rejects end_date earlier than start_date', () async {
      expect(
        () => db
            .into(db.resolutions)
            .insert(
              ResolutionsCompanion.insert(
                id: 'res-bad-dates',
                title: 'Invalid Timeline',
                category: const Value('education'),
                status: 'active',
                startDate: const Value('2026-12-10'),
                endDate: const Value('2026-12-05'),
                timezone: 'Asia/Kolkata',
                createdAt: 1000,
                updatedAt: 1000,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test(
      'enforces single open schedule version and single open pause per resolution',
      () async {
        await db
            .into(db.resolutions)
            .insert(
              ResolutionsCompanion.insert(
                id: 'res-1',
                title: 'Read Books',
                category: const Value('personal_development'),
                status: 'active',
                startDate: const Value('2026-12-01'),
                timezone: 'Asia/Kolkata',
                createdAt: 1000,
                updatedAt: 1000,
              ),
            );

        await db
            .into(db.resolutionSchedules)
            .insert(
              ResolutionSchedulesCompanion.insert(
                id: 'sched-1',
                resolutionId: 'res-1',
                recurrenceType: 'daily',
                selectedDaysMask: 127,
                effectiveFrom: '2026-12-01',
                createdAt: 1000,
              ),
            );

        expect(
          () => db
              .into(db.resolutionSchedules)
              .insert(
                ResolutionSchedulesCompanion.insert(
                  id: 'sched-2',
                  resolutionId: 'res-1',
                  recurrenceType: 'daily',
                  selectedDaysMask: 127,
                  effectiveFrom: '2026-12-02',
                  createdAt: 1001,
                ),
              ),
          throwsA(isA<SqliteException>()),
        );

        await db
            .into(db.resolutionPauseHistory)
            .insert(
              ResolutionPauseHistoryCompanion.insert(
                id: 'pause-1',
                resolutionId: 'res-1',
                pausedAt: 2000,
                pausedLocalDate: '2026-12-02',
                pausePolicy: 'extend_deadline',
              ),
            );

        expect(
          () => db
              .into(db.resolutionPauseHistory)
              .insert(
                ResolutionPauseHistoryCompanion.insert(
                  id: 'pause-2',
                  resolutionId: 'res-1',
                  pausedAt: 3000,
                  pausedLocalDate: '2026-12-03',
                  pausePolicy: 'extend_deadline',
                ),
              ),
          throwsA(isA<SqliteException>()),
        );
      },
    );

    test(
      'prevents duplicate target_progress_logs for the same activityLogId',
      () async {
        await db
            .into(db.resolutions)
            .insert(
              ResolutionsCompanion.insert(
                id: 'res-target',
                title: 'Run 100 km',
                category: const Value('health_fitness'),
                status: 'active',
                startDate: const Value('2026-12-01'),
                timezone: 'Asia/Kolkata',
                targetValue: const Value(100.0),
                targetUnit: const Value('km'),
                createdAt: 1000,
                updatedAt: 1000,
              ),
            );

        await db
            .into(db.targetProgressLogs)
            .insert(
              TargetProgressLogsCompanion.insert(
                id: 'log-1',
                resolutionId: 'res-target',
                deltaValue: 5.0,
                sourceType: 'daily_task',
                sourceActivityLogId: const Value('act-123'),
                loggedLocalDate: '2026-12-02',
                createdAt: 1000,
              ),
            );

        expect(
          () => db
              .into(db.targetProgressLogs)
              .insert(
                TargetProgressLogsCompanion.insert(
                  id: 'log-2',
                  resolutionId: 'res-target',
                  deltaValue: 5.0,
                  sourceType: 'daily_task',
                  sourceActivityLogId: const Value('act-123'),
                  loggedLocalDate: '2026-12-02',
                  createdAt: 1001,
                ),
              ),
          throwsA(isA<SqliteException>()),
        );
      },
    );
  });
}
