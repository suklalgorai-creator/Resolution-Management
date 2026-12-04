import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../data/datasources/daily_accountability_local_datasource.dart';
import '../../data/repositories/drift_daily_accountability_repository.dart';
import '../../domain/policies/generation_window_policy.dart';
import '../../domain/repositories/daily_accountability_repository.dart';
import '../../domain/services/flexible_weekly_progress_generator.dart';
import '../../domain/services/future_task_reconciler.dart';
import '../../domain/services/resolution_task_generator.dart';
import '../../domain/usecases/get_task_activity_history.dart';

final dailyAccountabilityLocalDataSourceProvider =
    Provider<DailyAccountabilityLocalDataSource>(
      (ref) =>
          DailyAccountabilityLocalDataSource(ref.watch(appDatabaseProvider)),
    );

final dailyAccountabilityRepositoryProvider =
    Provider<DailyAccountabilityRepository>(
      (ref) => DriftDailyAccountabilityRepository(
        ref.watch(dailyAccountabilityLocalDataSourceProvider),
      ),
    );

final generationWindowPolicyProvider = Provider<GenerationWindowPolicy>(
  (ref) => const GenerationWindowPolicy(),
);

final resolutionTaskGeneratorProvider = Provider<ResolutionTaskGenerator>(
  (ref) => const ResolutionTaskGenerator(),
);

final flexibleWeeklyProgressGeneratorProvider =
    Provider<FlexibleWeeklyProgressGenerator>(
      (ref) => FlexibleWeeklyProgressGenerator(
        ref.watch(dailyAccountabilityRepositoryProvider),
      ),
    );

final futureTaskReconcilerProvider = Provider<FutureTaskReconciler>(
  (ref) =>
      FutureTaskReconciler(ref.watch(dailyAccountabilityRepositoryProvider)),
);

final getTaskActivityHistoryProvider = Provider<GetTaskActivityHistory>(
  (ref) =>
      GetTaskActivityHistory(ref.watch(dailyAccountabilityRepositoryProvider)),
);
