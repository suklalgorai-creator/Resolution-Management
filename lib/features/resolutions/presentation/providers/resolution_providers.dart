import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/database_provider.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/utils/timezone_service.dart';
import '../../../daily_accountability/data/adapters/drift_daily_schedule_sync_adapter.dart';
import '../../../daily_accountability/domain/services/task_generation_coordinator.dart';
import '../../../daily_accountability/presentation/providers/daily_accountability_providers.dart';
import '../../../habits/presentation/providers/habit_providers.dart';
import '../../data/datasources/resolution_local_datasource.dart';
import '../../data/repositories/drift_resolution_repository.dart';
import '../../domain/calculators/activity_consistency_calculator.dart';
import '../../domain/calculators/milestone_progress_calculator.dart';
import '../../domain/calculators/resolution_priority_ranker.dart';
import '../../domain/calculators/target_progress_calculator.dart';
import '../../domain/calculators/time_progress_calculator.dart';
import '../../domain/entities/resolution.dart';
import '../../domain/entities/resolution_schedule.dart';
import '../../domain/ports/daily_schedule_sync_port.dart';
import '../../domain/ports/resolution_reminder_port.dart';
import '../../domain/repositories/resolution_repository.dart';
import '../../domain/usecases/activate_resolution.dart';
import '../../domain/usecases/archive_resolution.dart';
import '../../domain/usecases/close_not_achieved.dart';
import '../../domain/usecases/complete_resolution.dart';
import '../../domain/usecases/create_or_save_draft.dart';
import '../../domain/usecases/edit_resolution.dart';
import '../../domain/usecases/extend_deadline.dart';
import '../../domain/usecases/pause_resolution.dart';
import '../../domain/usecases/record_target_progress.dart';
import '../../domain/usecases/resume_resolution.dart';
import '../../domain/usecases/toggle_milestone.dart';
import '../../domain/usecases/unarchive_resolution.dart';

/// Default no-op adapter until the Notification Engine module is wired.
final class _NoopResolutionReminderPort implements ResolutionReminderPort {
  const _NoopResolutionReminderPort();

  @override
  Future<void> rescheduleRemindersForResolution({
    required Resolution resolution,
    ResolutionSchedule? schedule,
  }) async {}

  @override
  Future<void> scheduleResumeNudge({
    required String resolutionId,
    required DateTime triggerAtUtc,
  }) async {}

  @override
  Future<void> cancelAllReminders(String resolutionId) async {}
}

final appTimezoneServiceProvider = Provider<AppTimezoneService>(
  (ref) => const FlutterTimezoneService(),
);

final systemAppClockProvider = Provider<SystemAppClock>(
  (ref) => SystemAppClock(),
);

final appClockProvider = Provider<AppClock>(
  (ref) => ref.watch(systemAppClockProvider),
);

/// Coordinates deduplicated startup initialization and explicit/resume refresh
/// of the device's IANA timezone without polling timers.
final class AppTimezoneCoordinator {
  AppTimezoneCoordinator({
    required AppTimezoneService service,
    required SystemAppClock clock,
  }) : _service = service,
       _clock = clock;

  final AppTimezoneService _service;
  final SystemAppClock _clock;
  Future<String>? _inFlightRefresh;

  Future<String> initializeIfNeeded() {
    if (_clock.hasResolvedTimezone) {
      return Future<String>.value(_clock.currentTimezoneName());
    }
    return refresh();
  }

  Future<String> refresh() {
    final pending = _inFlightRefresh;
    if (pending != null) {
      return pending;
    }
    final future = _performRefresh();
    _inFlightRefresh = future;
    return future;
  }

  Future<String> _performRefresh() async {
    try {
      final result = await _service.resolveLocalIanaTimezone();
      _clock.applyResolution(result);
      return _clock.currentTimezoneName();
    } finally {
      _inFlightRefresh = null;
    }
  }
}

final appTimezoneCoordinatorProvider = Provider<AppTimezoneCoordinator>(
  (ref) => AppTimezoneCoordinator(
    service: ref.watch(appTimezoneServiceProvider),
    clock: ref.watch(systemAppClockProvider),
  ),
);

/// Resolves the device's IANA timezone once on startup without blocking UI.
final appTimezoneInitProvider = FutureProvider<String>(
  (ref) => ref.watch(appTimezoneCoordinatorProvider).initializeIfNeeded(),
);

final uuidGeneratorProvider = Provider<Uuid>((ref) => const Uuid());

final taskGenerationCoordinatorProvider = Provider<TaskGenerationCoordinator>(
  (ref) => TaskGenerationCoordinator(
    resolutionRepository: ref.watch(resolutionRepositoryProvider),
    habitRepository: ref.watch(habitRepositoryProvider),
    dailyRepository: ref.watch(dailyAccountabilityRepositoryProvider),
    clock: ref.watch(appClockProvider),
    idGenerator: ref.watch(uuidGeneratorProvider).v7,
    windowPolicy: ref.watch(generationWindowPolicyProvider),
    resolutionTaskGenerator: ref.watch(resolutionTaskGeneratorProvider),
    habitTaskGenerator: ref.watch(habitTaskGeneratorProvider),
    weeklyProgressGenerator: ref.watch(flexibleWeeklyProgressGeneratorProvider),
  ),
);

final dailyScheduleSyncPortProvider = Provider<DailyScheduleSyncPort>(
  (ref) => DriftDailyScheduleSyncAdapter(
    coordinator: ref.watch(taskGenerationCoordinatorProvider),
    dailyRepository: ref.watch(dailyAccountabilityRepositoryProvider),
    clock: ref.watch(appClockProvider),
  ),
);

final resolutionReminderPortProvider = Provider<ResolutionReminderPort>(
  (ref) => const _NoopResolutionReminderPort(),
);

final resolutionLocalDataSourceProvider = Provider<ResolutionLocalDataSource>(
  (ref) => ResolutionLocalDataSource(ref.watch(appDatabaseProvider)),
);

final resolutionRepositoryProvider = Provider<ResolutionRepository>(
  (ref) =>
      DriftResolutionRepository(ref.watch(resolutionLocalDataSourceProvider)),
);

// Calculators
final timeProgressCalculatorProvider = Provider<TimeProgressCalculator>(
  (ref) => const TimeProgressCalculator(),
);

final activityConsistencyCalculatorProvider =
    Provider<ActivityConsistencyCalculator>(
      (ref) => const ActivityConsistencyCalculator(),
    );

final targetProgressCalculatorProvider = Provider<TargetProgressCalculator>(
  (ref) => const TargetProgressCalculator(),
);

final milestoneProgressCalculatorProvider =
    Provider<MilestoneProgressCalculator>(
      (ref) => const MilestoneProgressCalculator(),
    );

final resolutionPriorityRankerProvider = Provider<ResolutionPriorityRanker>(
  (ref) => const ResolutionPriorityRanker(),
);

// UseCases
final createOrSaveDraftProvider = Provider<CreateOrSaveDraft>(
  (ref) => CreateOrSaveDraft(
    repository: ref.watch(resolutionRepositoryProvider),
    scheduleSyncPort: ref.watch(dailyScheduleSyncPortProvider),
    reminderPort: ref.watch(resolutionReminderPortProvider),
    clock: ref.watch(appClockProvider),
    idGenerator: ref.watch(uuidGeneratorProvider).v7,
  ),
);

final activateResolutionProvider = Provider<ActivateResolution>(
  (ref) => ActivateResolution(
    repository: ref.watch(resolutionRepositoryProvider),
    scheduleSyncPort: ref.watch(dailyScheduleSyncPortProvider),
    reminderPort: ref.watch(resolutionReminderPortProvider),
    clock: ref.watch(appClockProvider),
    idGenerator: ref.watch(uuidGeneratorProvider).v7,
  ),
);

final editResolutionProvider = Provider<EditResolution>(
  (ref) => EditResolution(
    repository: ref.watch(resolutionRepositoryProvider),
    scheduleSyncPort: ref.watch(dailyScheduleSyncPortProvider),
    reminderPort: ref.watch(resolutionReminderPortProvider),
    clock: ref.watch(appClockProvider),
    idGenerator: ref.watch(uuidGeneratorProvider).v7,
  ),
);

final pauseResolutionProvider = Provider<PauseResolution>(
  (ref) => PauseResolution(
    repository: ref.watch(resolutionRepositoryProvider),
    scheduleSyncPort: ref.watch(dailyScheduleSyncPortProvider),
    reminderPort: ref.watch(resolutionReminderPortProvider),
    clock: ref.watch(appClockProvider),
    idGenerator: ref.watch(uuidGeneratorProvider).v7,
  ),
);

final resumeResolutionProvider = Provider<ResumeResolution>(
  (ref) => ResumeResolution(
    repository: ref.watch(resolutionRepositoryProvider),
    scheduleSyncPort: ref.watch(dailyScheduleSyncPortProvider),
    reminderPort: ref.watch(resolutionReminderPortProvider),
    clock: ref.watch(appClockProvider),
    idGenerator: ref.watch(uuidGeneratorProvider).v7,
  ),
);

final extendDeadlineProvider = Provider<ExtendDeadline>(
  (ref) => ExtendDeadline(
    repository: ref.watch(resolutionRepositoryProvider),
    scheduleSyncPort: ref.watch(dailyScheduleSyncPortProvider),
    reminderPort: ref.watch(resolutionReminderPortProvider),
    clock: ref.watch(appClockProvider),
    idGenerator: ref.watch(uuidGeneratorProvider).v7,
  ),
);

final completeResolutionProvider = Provider<CompleteResolution>(
  (ref) => CompleteResolution(
    repository: ref.watch(resolutionRepositoryProvider),
    scheduleSyncPort: ref.watch(dailyScheduleSyncPortProvider),
    reminderPort: ref.watch(resolutionReminderPortProvider),
    clock: ref.watch(appClockProvider),
    idGenerator: ref.watch(uuidGeneratorProvider).v7,
  ),
);

final closeNotAchievedProvider = Provider<CloseNotAchieved>(
  (ref) => CloseNotAchieved(
    repository: ref.watch(resolutionRepositoryProvider),
    scheduleSyncPort: ref.watch(dailyScheduleSyncPortProvider),
    reminderPort: ref.watch(resolutionReminderPortProvider),
    clock: ref.watch(appClockProvider),
    idGenerator: ref.watch(uuidGeneratorProvider).v7,
  ),
);

final archiveResolutionProvider = Provider<ArchiveResolution>(
  (ref) => ArchiveResolution(
    repository: ref.watch(resolutionRepositoryProvider),
    scheduleSyncPort: ref.watch(dailyScheduleSyncPortProvider),
    reminderPort: ref.watch(resolutionReminderPortProvider),
    clock: ref.watch(appClockProvider),
    idGenerator: ref.watch(uuidGeneratorProvider).v7,
  ),
);

final unarchiveResolutionProvider = Provider<UnarchiveResolution>(
  (ref) => UnarchiveResolution(
    repository: ref.watch(resolutionRepositoryProvider),
    clock: ref.watch(appClockProvider),
    idGenerator: ref.watch(uuidGeneratorProvider).v7,
  ),
);

final recordTargetProgressProvider = Provider<RecordTargetProgress>(
  (ref) => RecordTargetProgress(
    repository: ref.watch(resolutionRepositoryProvider),
    clock: ref.watch(appClockProvider),
    idGenerator: ref.watch(uuidGeneratorProvider).v7,
  ),
);

final toggleMilestoneProvider = Provider<ToggleMilestone>(
  (ref) => ToggleMilestone(
    repository: ref.watch(resolutionRepositoryProvider),
    clock: ref.watch(appClockProvider),
  ),
);

/// Watches active resolutions sorted deterministically by [ResolutionPriorityRanker].
final activeResolutionsProvider = StreamProvider<List<Resolution>>((ref) {
  final ranker = ref.watch(resolutionPriorityRankerProvider);
  final clock = ref.watch(appClockProvider);
  return ref
      .watch(resolutionRepositoryProvider)
      .watchByStatuses({ResolutionStatus.active})
      .map((items) => ranker.rankActive(items, today: clock.todayLocal()));
});
