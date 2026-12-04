import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../data/datasources/habit_local_datasource.dart';
import '../../data/repositories/drift_habit_repository.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../domain/services/habit_recurrence_evaluator.dart';
import '../../domain/services/habit_task_generator.dart';

final habitLocalDataSourceProvider = Provider<HabitLocalDataSource>(
  (ref) => HabitLocalDataSource(ref.watch(appDatabaseProvider)),
);

final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => DriftHabitRepository(ref.watch(habitLocalDataSourceProvider)),
);

final habitRecurrenceEvaluatorProvider = Provider<HabitRecurrenceEvaluator>(
  (ref) => const HabitRecurrenceEvaluator(),
);

final habitTaskGeneratorProvider = Provider<HabitTaskGenerator>(
  (ref) => HabitTaskGenerator(
    recurrenceEvaluator: ref.watch(habitRecurrenceEvaluatorProvider),
  ),
);
