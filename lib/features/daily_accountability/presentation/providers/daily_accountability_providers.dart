import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_provider.dart';
import '../../data/datasources/daily_accountability_local_datasource.dart';
import '../../data/repositories/drift_daily_accountability_repository.dart';
import '../../domain/repositories/daily_accountability_repository.dart';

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
