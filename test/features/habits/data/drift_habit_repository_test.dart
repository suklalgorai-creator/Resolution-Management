import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/habits/data/datasources/habit_local_datasource.dart';
import 'package:resolution_assistant/features/habits/data/repositories/drift_habit_repository.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit.dart';
import 'package:resolution_assistant/features/habits/domain/entities/habit_pause_record.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_schedule.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

Habit _buildHabit({
  required String id,
  String title = 'Evening Walk',
  HabitStatus status = HabitStatus.active,
  HabitStatus? preArchiveStatus,
  int createdAt = 1000,
  int updatedAt = 1000,
  int? archivedAt,
}) {
  return Habit(
    id: id,
    title: title,
    category: HabitCategory.healthFitness,
    status: status,
    preArchiveStatus: preArchiveStatus,
    startDate: const LocalDate(2026, 6, 1),
    recurrenceType: HabitRecurrenceType.daily,
    selectedDaysMask: ResolutionSchedule.allDaysMask,
    preferredTimeMinutes: 1140,
    expectedDurationMinutes: 20,
    timezone: 'Asia/Kolkata',
    createdAtUtcMillis: createdAt,
    updatedAtUtcMillis: updatedAt,
    archivedAtUtcMillis: archivedAt,
  );
}

void main() {
  late AppDatabase db;
  late DriftHabitRepository repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = DriftHabitRepository(HabitLocalDataSource(db));
  });

  tearDown(() async {
    await db.close();
  });

  group('DriftHabitRepository', () {
    test('saves, fetches, validates titles, and watches by status', () async {
      expect(
        () => repository.saveHabit(_buildHabit(id: 'bad', title: '   ')),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => repository.saveHabit(
          _buildHabit(id: 'long', title: List.filled(121, 'a').join()),
        ),
        throwsA(isA<DomainValidationException>()),
      );

      final h1 = _buildHabit(
        id: 'h-1',
        title: 'Read 10 pages',
        createdAt: 1000,
      );
      final h2 = _buildHabit(
        id: 'h-2',
        title: 'Stretch',
        status: HabitStatus.paused,
        createdAt: 2000,
      );
      await repository.saveHabit(h1);
      await repository.saveHabit(h2);

      final fetched = await repository.getHabitById('h-1');
      expect(fetched?.title, 'Read 10 pages');
      expect(fetched?.status, HabitStatus.active);

      final active = await repository.getActiveHabits();
      expect(active.map((h) => h.id), ['h-1']);

      final watched = await repository.watchByStatuses({
        HabitStatus.active,
        HabitStatus.paused,
      }).first;
      expect(watched.map((h) => h.id), ['h-1', 'h-2']);
      expect(await repository.watchByStatuses(const {}).first, isEmpty);
    });

    test(
      'applies pause, enforces single open pause, resumes, and archives atomically',
      () async {
        final active = _buildHabit(id: 'h-1', createdAt: 1000);
        await repository.saveHabit(active);

        final openPause = const HabitPauseRecord(
          id: 'hp-1',
          habitId: 'h-1',
          pausedAtUtcMillis: 2000,
          pausedLocalDate: LocalDate(2026, 6, 10),
          reason: 'Out of town',
        );

        await repository.applyPause(
          habit: active.copyWith(
            status: HabitStatus.paused,
            updatedAtUtcMillis: 2000,
          ),
          pauseRecord: openPause,
        );

        expect(
          (await repository.getHabitById('h-1'))?.status,
          HabitStatus.paused,
        );
        final fetchedOpen = await repository.getOpenPause('h-1');
        expect(fetchedOpen?.id, 'hp-1');
        expect(fetchedOpen?.isCurrentlyPaused, isTrue);

        // Concurrent second open pause must be rejected by uq_habit_open_pause
        // and roll back the habit update inside the transaction.
        await expectLater(
          repository.applyPause(
            habit: active.copyWith(
              status: HabitStatus.paused,
              updatedAtUtcMillis: 2500,
            ),
            pauseRecord: const HabitPauseRecord(
              id: 'hp-dup',
              habitId: 'h-1',
              pausedAtUtcMillis: 2500,
              pausedLocalDate: LocalDate(2026, 6, 11),
            ),
          ),
          throwsA(isA<SqliteException>()),
        );
        expect(
          (await repository.getHabitById('h-1'))?.updatedAtUtcMillis,
          2000,
        );

        // Resume closes the open pause record and preserves history.
        final closedPause = fetchedOpen!.close(
          resumedAtUtcMillis: 3000,
          resumedLocalDate: const LocalDate(2026, 6, 13),
        );
        await repository.applyResume(
          habit: active.copyWith(
            status: HabitStatus.active,
            updatedAtUtcMillis: 3000,
          ),
          closedPause: closedPause,
        );
        expect(
          (await repository.getHabitById('h-1'))?.status,
          HabitStatus.active,
        );
        expect(await repository.getOpenPause('h-1'), isNull);

        // Pause again, then archive while closing the open pause cleanly.
        final secondPause = const HabitPauseRecord(
          id: 'hp-2',
          habitId: 'h-1',
          pausedAtUtcMillis: 4000,
          pausedLocalDate: LocalDate(2026, 6, 14),
        );
        await repository.applyPause(
          habit: active.copyWith(
            status: HabitStatus.paused,
            updatedAtUtcMillis: 4000,
          ),
          pauseRecord: secondPause,
        );

        await repository.updateStatus(
          habit: active.copyWith(
            status: HabitStatus.archived,
            preArchiveStatus: HabitStatus.paused,
            updatedAtUtcMillis: 5000,
            archivedAtUtcMillis: 5000,
          ),
          closedPause: secondPause.close(
            resumedAtUtcMillis: 5000,
            resumedLocalDate: const LocalDate(2026, 6, 15),
          ),
        );

        final archived = await repository.getHabitById('h-1');
        expect(archived?.status, HabitStatus.archived);
        expect(archived?.preArchiveStatus, HabitStatus.paused);
        expect(await repository.getOpenPause('h-1'), isNull);

        final history = await repository.getPauseHistory('h-1');
        expect(history.map((p) => p.id), ['hp-1', 'hp-2']);
        expect(history.every((p) => !p.isCurrentlyPaused), isTrue);
      },
    );
  });
}
