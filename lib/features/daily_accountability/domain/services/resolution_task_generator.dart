import '../../../../core/utils/local_date.dart';
import '../../../resolutions/domain/entities/resolution.dart';
import '../../../resolutions/domain/entities/resolution_pause_record.dart';
import '../../../resolutions/domain/entities/resolution_schedule.dart';
import '../entities/daily_task.dart';
import '../enums/activity_source_type.dart';
import '../enums/daily_task_status.dart';

typedef DailySlotCountResolver =
    int Function(ResolutionSchedule schedule, LocalDate date);

/// Plan output produced by [ResolutionTaskGenerator] for one Resolution.
final class ResolutionGenerationPlan {
  const ResolutionGenerationPlan({
    required this.tasks,
    required this.validSlots,
  });

  final List<DailyTask> tasks;
  final Set<(LocalDate, int)> validSlots;
}

/// Pure generator mapping an active [Resolution], its effective-dated
/// [ResolutionSchedule] versions, and [ResolutionPauseRecord] windows into
/// deterministic [DailyTask] plans (excluding flexible weekly targets).
final class ResolutionTaskGenerator {
  const ResolutionTaskGenerator({DailySlotCountResolver? slotCountResolver})
    : _slotCountResolver = slotCountResolver ?? _defaultSlotCount;

  final DailySlotCountResolver _slotCountResolver;

  static int _defaultSlotCount(ResolutionSchedule schedule, LocalDate date) =>
      1;

  ResolutionGenerationPlan generate({
    required Resolution resolution,
    required List<ResolutionSchedule> schedules,
    required List<ResolutionPauseRecord> pauseHistory,
    required LocalDate fromDate,
    required LocalDate toDateInclusive,
    required LocalDate today,
    required String timezone,
    required int nowUtcMillis,
    required String Function() idGenerator,
  }) {
    if (resolution.status != ResolutionStatus.active ||
        resolution.startDate == null ||
        schedules.isEmpty ||
        toDateInclusive < fromDate) {
      return const ResolutionGenerationPlan(tasks: [], validSlots: {});
    }

    // Never backfill earlier than max(startDate, firstActivatedLocalDate).
    final activationAnchor = resolution.firstActivatedLocalDate;
    var anchorStart = resolution.startDate!;
    if (activationAnchor != null && activationAnchor > anchorStart) {
      anchorStart = activationAnchor;
    }
    final effectiveStart = anchorStart > fromDate ? anchorStart : fromDate;

    final endDate = resolution.endDate;
    final effectiveEnd = (endDate != null && endDate < toDateInclusive)
        ? endDate
        : toDateInclusive;

    if (effectiveEnd < effectiveStart) {
      return const ResolutionGenerationPlan(tasks: [], validSlots: {});
    }

    final tasks = <DailyTask>[];
    final validSlots = <(LocalDate, int)>{};

    var cursor = effectiveStart;
    while (cursor <= effectiveEnd) {
      final isPaused = pauseHistory.any(
        (p) => p.containsDate(cursor, today: today),
      );
      if (!isPaused) {
        final schedule = _effectiveScheduleForDate(schedules, cursor);
        if (schedule != null && !_isFlexibleWeekly(schedule)) {
          if (schedule.isScheduledOn(cursor)) {
            final slotCount = _slotCountResolver(schedule, cursor);
            for (var slot = 0; slot < slotCount; slot++) {
              validSlots.add((cursor, slot));
              tasks.add(
                DailyTask(
                  id: idGenerator(),
                  sourceType: ActivitySourceType.resolution,
                  sourceId: resolution.id,
                  scheduleVersionId: schedule.id,
                  localDate: cursor,
                  slotIndex: slot,
                  titleSnapshot: resolution.title,
                  categorySnapshot: resolution.category?.storageKey,
                  preferredTimeMinutes: schedule.preferredTimeMinutes,
                  expectedDurationMinutes: schedule.expectedDurationMinutes,
                  plannedQuantity: schedule.dailyQuantity,
                  quantityUnit: resolution.targetUnit,
                  status: DailyTaskStatus.notStarted,
                  timezone: timezone,
                  createdAtUtcMillis: nowUtcMillis,
                  updatedAtUtcMillis: nowUtcMillis,
                ),
              );
            }
          }
        }
      }
      cursor = cursor.addDays(1);
    }

    return ResolutionGenerationPlan(
      tasks: List<DailyTask>.unmodifiable(tasks),
      validSlots: Set<(LocalDate, int)>.unmodifiable(validSlots),
    );
  }

  static bool _isFlexibleWeekly(ResolutionSchedule schedule) =>
      schedule.recurrenceType == RecurrenceType.weekly &&
      schedule.weeklyTargetCount != null;

  /// Picks the active schedule version covering [date]. When overlapping versions
  /// exist (e.g., future-scheduled vs current), prefers the newest `effectiveFrom`.
  static ResolutionSchedule? _effectiveScheduleForDate(
    List<ResolutionSchedule> schedules,
    LocalDate date,
  ) {
    ResolutionSchedule? best;
    for (final candidate in schedules) {
      if (!candidate.isEffectiveOn(date)) continue;
      if (best == null ||
          candidate.effectiveFrom > best.effectiveFrom ||
          (candidate.effectiveFrom == best.effectiveFrom &&
              candidate.createdAtUtcMillis > best.createdAtUtcMillis)) {
        best = candidate;
      }
    }
    return best;
  }
}
