import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/resolution.dart';
import '../../domain/entities/resolution_audit_event.dart';
import '../../domain/entities/resolution_milestone.dart';
import '../../domain/entities/resolution_pause_record.dart';
import '../../domain/entities/resolution_progress.dart';
import '../../domain/entities/resolution_schedule.dart';
import '../../domain/ports/daily_schedule_sync_port.dart';
import 'resolution_providers.dart';

final class ResolutionDetailViewData {
  const ResolutionDetailViewData({
    required this.resolution,
    required this.schedules,
    required this.currentSchedule,
    required this.milestones,
    required this.pauseHistory,
    required this.auditEvents,
    required this.activityHistory,
    required this.progress,
  });

  final Resolution resolution;
  final List<ResolutionSchedule> schedules;
  final ResolutionSchedule? currentSchedule;
  final List<ResolutionMilestone> milestones;
  final List<ResolutionPauseRecord> pauseHistory;
  final List<ResolutionAuditEvent> auditEvents;
  final List<ActivityLogSummary> activityHistory;
  final ResolutionProgressSummary progress;
}

final resolutionDetailProvider = FutureProvider.autoDispose
    .family<ResolutionDetailViewData?, String>((ref, resolutionId) async {
      final repo = ref.watch(resolutionRepositoryProvider);
      final resolution = await repo.getById(resolutionId);
      if (resolution == null) return null;

      final scheduleSync = ref.watch(dailyScheduleSyncPortProvider);
      final clock = ref.watch(appClockProvider);
      final today = clock.todayLocal();

      final schedules = await repo.getSchedules(resolutionId);
      final currentSchedule = await repo.getCurrentSchedule(resolutionId);
      final milestones = await repo.getMilestones(resolutionId);
      final pauses = await repo.getPauseHistory(resolutionId);
      final audits = await repo.getAuditEvents(resolutionId);
      final activities = await scheduleSync.getActivityHistory(
        resolutionId,
        fromDate: resolution.startDate,
        toDateInclusive: today,
        limit: 500,
      );

      final timeCalc = ref.watch(timeProgressCalculatorProvider);
      final consistencyCalc = ref.watch(activityConsistencyCalculatorProvider);
      final targetCalc = ref.watch(targetProgressCalculatorProvider);
      final milestoneCalc = ref.watch(milestoneProgressCalculatorProvider);

      final progress = ResolutionProgressSummary(
        asOfDate: today,
        timeProgress: timeCalc.calculate(
          resolution: resolution,
          pauseHistory: pauses,
          today: today,
        ),
        consistency: consistencyCalc.calculate(
          resolution: resolution,
          schedules: schedules,
          pauseHistory: pauses,
          activityHistory: activities,
          today: today,
        ),
        targetProgress: targetCalc.calculate(resolution),
        milestoneProgress: milestoneCalc.calculate(milestones),
      );

      return ResolutionDetailViewData(
        resolution: resolution,
        schedules: schedules,
        currentSchedule: currentSchedule,
        milestones: milestones,
        pauseHistory: pauses,
        auditEvents: audits,
        activityHistory: activities,
        progress: progress,
      );
    });
