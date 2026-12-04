import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/daily_accountability/domain/ports/rollover_source_eligibility_port.dart';
import '../../features/daily_accountability/domain/ports/target_attribution_port.dart';
import '../../features/daily_accountability/domain/usecases/complete_daily_task.dart';
import '../../features/daily_accountability/domain/usecases/correct_historical_activity.dart';
import '../../features/daily_accountability/domain/usecases/log_partial_daily_task.dart';
import '../../features/daily_accountability/domain/usecases/reverse_daily_task_activity.dart';
import '../../features/daily_accountability/domain/usecases/rollover_missed_tasks.dart';
import '../../features/daily_accountability/domain/usecases/skip_daily_task.dart';
import '../../features/daily_accountability/domain/usecases/task_transition_executor.dart';
import '../../features/daily_accountability/presentation/providers/daily_accountability_providers.dart';
import '../../features/habits/presentation/providers/habit_providers.dart';
import '../../features/resolutions/data/adapters/drift_target_attribution_adapter.dart';
import '../../features/resolutions/presentation/providers/resolution_providers.dart';
import 'rollover_source_eligibility_adapter.dart';

final activityTargetAttributionPortProvider =
    Provider<ActivityTargetAttributionPort>(
      (ref) => DriftTargetAttributionAdapter(
        resolutionRepository: ref.watch(resolutionRepositoryProvider),
        recordTargetProgress: ref.watch(recordTargetProgressProvider),
      ),
    );

final rolloverSourceEligibilityPortProvider =
    Provider<RolloverSourceEligibilityPort>(
      (ref) => RolloverSourceEligibilityAdapter(
        habitRepository: ref.watch(habitRepositoryProvider),
      ),
    );

final taskTransitionExecutorProvider = Provider<TaskTransitionExecutor>(
  (ref) => TaskTransitionExecutor(
    dailyRepository: ref.watch(dailyAccountabilityRepositoryProvider),
    clock: ref.watch(appClockProvider),
    idGenerator: ref.watch(uuidGeneratorProvider).v7,
    targetAttributionPort: ref.watch(activityTargetAttributionPortProvider),
  ),
);

final completeDailyTaskProvider = Provider<CompleteDailyTask>(
  (ref) => CompleteDailyTask(ref.watch(taskTransitionExecutorProvider)),
);

final logPartialDailyTaskProvider = Provider<LogPartialDailyTask>(
  (ref) => LogPartialDailyTask(ref.watch(taskTransitionExecutorProvider)),
);

final skipDailyTaskProvider = Provider<SkipDailyTask>(
  (ref) => SkipDailyTask(ref.watch(taskTransitionExecutorProvider)),
);

final reverseDailyTaskActivityProvider = Provider<ReverseDailyTaskActivity>(
  (ref) => ReverseDailyTaskActivity(
    executor: ref.watch(taskTransitionExecutorProvider),
    dailyRepository: ref.watch(dailyAccountabilityRepositoryProvider),
    clock: ref.watch(appClockProvider),
  ),
);

final correctHistoricalActivityProvider = Provider<CorrectHistoricalActivity>(
  (ref) => CorrectHistoricalActivity(ref.watch(taskTransitionExecutorProvider)),
);

final rolloverMissedTasksProvider = Provider<RolloverMissedTasks>(
  (ref) => RolloverMissedTasks(
    dailyRepository: ref.watch(dailyAccountabilityRepositoryProvider),
    executor: ref.watch(taskTransitionExecutorProvider),
    clock: ref.watch(appClockProvider),
    eligibilityPort: ref.watch(rolloverSourceEligibilityPortProvider),
  ),
);
