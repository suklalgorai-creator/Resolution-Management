import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/database/app_database.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/resolutions/data/datasources/resolution_local_datasource.dart';
import 'package:resolution_assistant/features/resolutions/data/repositories/drift_resolution_repository.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution_milestone.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';
import 'package:resolution_assistant/features/resolutions/domain/usecases/toggle_milestone.dart';

final class _FixedClock implements AppClock {
  const _FixedClock();

  @override
  DateTime nowUtc() => DateTime.utc(2026, 12, 3, 12, 0);

  @override
  LocalDate todayLocal() => const LocalDate(2026, 12, 3);

  @override
  String currentTimezoneName() => 'Asia/Kolkata';
}

void main() {
  late AppDatabase db;
  late DriftResolutionRepository repository;
  late ToggleMilestone toggleMilestone;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = DriftResolutionRepository(ResolutionLocalDataSource(db));
    toggleMilestone = ToggleMilestone(
      repository: repository,
      clock: const _FixedClock(),
    );
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'toggles milestone completion and rejects terminal/archived parents',
    () async {
      await repository.saveResolution(
        resolution: const Resolution(
          id: 'res-m1',
          title: 'Learn Flutter',
          category: ResolutionCategory.education,
          status: ResolutionStatus.active,
          startDate: LocalDate(2026, 12, 1),
          timezone: 'Asia/Kolkata',
          createdAtUtcMillis: 1000,
          updatedAtUtcMillis: 1000,
        ),
        milestones: const [
          ResolutionMilestone(
            id: 'ms-1',
            resolutionId: 'res-m1',
            title: 'Widgets',
            sequence: 0,
            createdAtUtcMillis: 1000,
          ),
        ],
      );

      final completed = await toggleMilestone('ms-1');
      expect(completed.isCompleted, isTrue);
      expect(completed.completedAtUtcMillis, isNotNull);

      final reverted = await toggleMilestone('ms-1');
      expect(reverted.isCompleted, isFalse);
      expect(reverted.completedAtUtcMillis, isNull);

      // Parent becomes Completed -> toggling milestone must reject.
      final parent = await repository.getById('res-m1');
      await repository.updateResolution(
        resolution: parent!.copyWith(
          status: ResolutionStatus.completed,
          completedAtUtcMillis: 2000,
        ),
      );
      await expectLater(
        toggleMilestone('ms-1'),
        throwsA(isA<InvalidLifecycleTransitionException>()),
      );

      await expectLater(
        toggleMilestone('missing-id'),
        throwsA(isA<ResolutionNotFoundException>()),
      );
    },
  );
}
