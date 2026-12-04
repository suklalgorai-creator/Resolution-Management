import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/core/utils/weekday_mask.dart';
import 'package:resolution_assistant/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:resolution_assistant/features/habits/data/repositories/drift_habit_repository.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit_pause_record.dart';

Habit _buildHabit({
  required String id,
  HabitStatus status = HabitStatus.active,
  HabitStatus? preArchiveStatus,
  int? archivedAt,
  LocalDate? archivedLocalDate,
}) {
  return Habit(
    id: id,
    title: 'Evening Journal',
    category: HabitCategory.mindfulness,
    status: status,
    preArchiveStatus: preArchiveStatus,
    startDate: const LocalDate(2026, 6, 1),
    recurrenceType: HabitRecurrenceType.daily,
    selectedDaysMask: WeekdayMask.allDays,
    timezone: 'Asia/Kolkata',
    createdAtUtcMillis: 1000,
    updatedAtUtcMillis: 1000,
    archivedAtUtcMillis: archivedAt,
    archivedLocalDate: archivedLocalDate,
  );
}

void main() {
  late AppDatabase db;
  late DriftHabitRepository habitRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    habitRepo = DriftHabitRepository(HabitLocalDataSource(db));
  });

  tearDown(() async {
    await db.close();
  });

  group('Phase 5.4 Batch 1.1 — HabitRolloverSnapshot edge cases', () {
    test(
      'returns empty map when all requested Habit IDs are absent even with other rows stored',
      () async {
        await habitRepo.saveHabit(_buildHabit(id: 'hab-present'));
        expect(
          await habitRepo.getRolloverSnapshotsByIds(const {
            'absent-1',
            'absent-2',
          }),
          isEmpty,
        );
      },
    );

    test(
      'preserves open pause intervals, soft-deleted pause history, and exact archivedAtUtcMillis',
      () async {
        final openPaused = _buildHabit(id: 'hab-open-pause');
        await habitRepo.saveHabit(openPaused);
        await habitRepo.applyPause(
          habit: openPaused.copyWith(
            status: HabitStatus.paused,
            updatedAtUtcMillis: 2500,
          ),
          pauseRecord: const HabitPauseRecord(
            id: 'hp-open-1',
            habitId: 'hab-open-pause',
            pausedAtUtcMillis: 2500,
            pausedLocalDate: LocalDate(2026, 6, 11),
          ),
        );

        final deletedPaused = _buildHabit(id: 'hab-del-paused');
        await habitRepo.saveHabit(deletedPaused);
        await habitRepo.applyPause(
          habit: deletedPaused.copyWith(
            status: HabitStatus.paused,
            updatedAtUtcMillis: 3500,
          ),
          pauseRecord: const HabitPauseRecord(
            id: 'hp-del-open',
            habitId: 'hab-del-paused',
            pausedAtUtcMillis: 3500,
            pausedLocalDate: LocalDate(2026, 6, 13),
          ),
        );
        await (db.update(db.habits)
              ..where((t) => t.id.equals('hab-del-paused')))
            .write(const HabitsCompanion(deletedAt: Value(4500)));

        await habitRepo.saveHabit(
          _buildHabit(
            id: 'hab-arch-legacy',
            status: HabitStatus.archived,
            preArchiveStatus: HabitStatus.active,
            archivedAt: 1781520000123,
          ),
        );
        await habitRepo.saveHabit(
          _buildHabit(
            id: 'hab-arch-v4',
            status: HabitStatus.archived,
            preArchiveStatus: HabitStatus.paused,
            archivedAt: 1781606400456,
            archivedLocalDate: const LocalDate(2026, 6, 16),
          ),
        );

        final snapshots = await habitRepo.getRolloverSnapshotsByIds(const {
          'hab-open-pause',
          'hab-del-paused',
          'hab-arch-legacy',
          'hab-arch-v4',
        });

        final openSnap = snapshots['hab-open-pause']!;
        expect(openSnap.status, HabitStatus.paused);
        expect(openSnap.isDeleted, isFalse);
        expect(openSnap.archivedAtUtcMillis, isNull);
        expect(openSnap.archivedLocalDate, isNull);
        expect(openSnap.pauseHistory.length, 1);
        expect(openSnap.pauseHistory.single.id, 'hp-open-1');
        expect(openSnap.pauseHistory.single.isCurrentlyPaused, isTrue);
        expect(openSnap.pauseHistory.single.resumedAtUtcMillis, isNull);

        final delSnap = snapshots['hab-del-paused']!;
        expect(delSnap.isDeleted, isTrue);
        expect(delSnap.pauseHistory.map((p) => p.id), const ['hp-del-open']);

        final legacySnap = snapshots['hab-arch-legacy']!;
        expect(legacySnap.status, HabitStatus.archived);
        expect(legacySnap.isDeleted, isFalse);
        expect(legacySnap.archivedAtUtcMillis, 1781520000123);
        expect(legacySnap.archivedLocalDate, isNull);
        expect(legacySnap.pauseHistory, isEmpty);

        final v4Snap = snapshots['hab-arch-v4']!;
        expect(v4Snap.status, HabitStatus.archived);
        expect(v4Snap.isDeleted, isFalse);
        expect(v4Snap.archivedAtUtcMillis, 1781606400456);
        expect(v4Snap.archivedLocalDate, const LocalDate(2026, 6, 16));
        expect(v4Snap.pauseHistory, isEmpty);
      },
    );
  });
}
