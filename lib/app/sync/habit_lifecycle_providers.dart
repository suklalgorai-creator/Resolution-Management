import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/daily_accountability/data/adapters/drift_habit_schedule_sync_adapter.dart';
import '../../features/habits/domain/ports/habit_schedule_sync_port.dart';
import '../../features/habits/domain/usecases/archive_habit.dart';
import '../../features/habits/domain/usecases/pause_habit.dart';
import '../../features/habits/domain/usecases/resume_habit.dart';
import '../../features/habits/domain/usecases/unarchive_habit.dart';
import '../../features/habits/presentation/providers/habit_providers.dart';
import '../../features/resolutions/presentation/providers/resolution_providers.dart';

export '../../features/habits/presentation/providers/habit_providers.dart'
    show habitRepositoryProvider;
export 'accountability_execution_providers.dart'
    show rolloverSourceEligibilityPortProvider;

final driftHabitScheduleSyncAdapterProvider =
    Provider<DriftHabitScheduleSyncAdapter>(
      (ref) => DriftHabitScheduleSyncAdapter(
        coordinator: ref.watch(taskGenerationCoordinatorProvider),
      ),
    );

final habitScheduleSyncPortProvider = Provider<HabitScheduleSyncPort>(
  (ref) => ref.watch(driftHabitScheduleSyncAdapterProvider),
);

final pauseHabitProvider = Provider<PauseHabit>(
  (ref) => PauseHabit(
    habitRepository: ref.watch(habitRepositoryProvider),
    scheduleSyncPort: ref.watch(habitScheduleSyncPortProvider),
    clock: ref.watch(appClockProvider),
    idGenerator: ref.watch(uuidGeneratorProvider).v7,
  ),
);

final resumeHabitProvider = Provider<ResumeHabit>(
  (ref) => ResumeHabit(
    habitRepository: ref.watch(habitRepositoryProvider),
    scheduleSyncPort: ref.watch(habitScheduleSyncPortProvider),
    clock: ref.watch(appClockProvider),
  ),
);

final archiveHabitProvider = Provider<ArchiveHabit>(
  (ref) => ArchiveHabit(
    habitRepository: ref.watch(habitRepositoryProvider),
    scheduleSyncPort: ref.watch(habitScheduleSyncPortProvider),
    clock: ref.watch(appClockProvider),
  ),
);

final unarchiveHabitProvider = Provider<UnarchiveHabit>(
  (ref) => UnarchiveHabit(
    habitRepository: ref.watch(habitRepositoryProvider),
    scheduleSyncPort: ref.watch(habitScheduleSyncPortProvider),
    clock: ref.watch(appClockProvider),
  ),
);
