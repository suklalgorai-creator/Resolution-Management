import '../../../../core/utils/local_date.dart';
import '../entities/resolution.dart';
import '../entities/resolution_audit_event.dart';
import '../entities/resolution_milestone.dart';
import '../entities/resolution_pause_record.dart';
import '../entities/resolution_schedule.dart';
import '../entities/target_progress_entry.dart';

/// Abstract persistence boundary for Resolution Management (`01-prd`, `03-technical-spec`).
abstract interface class ResolutionRepository {
  Stream<List<Resolution>> watchByStatuses(Set<ResolutionStatus> statuses);

  Future<List<Resolution>> getByStatuses(Set<ResolutionStatus> statuses);

  Future<Resolution?> getById(String id);

  Future<void> saveResolution({
    required Resolution resolution,
    ResolutionSchedule? initialSchedule,
    List<ResolutionMilestone> milestones = const [],
    TargetProgressEntry? initialTargetProgress,
    ResolutionAuditEvent? auditEvent,
  });

  Future<void> updateResolution({
    required Resolution resolution,
    ResolutionAuditEvent? auditEvent,
  });

  /// Atomically updates resolution, closes/replaces overlapping open schedule
  /// versions, inserts [newSchedule], and appends [auditEvent].
  Future<void> applyScheduleVersion({
    required Resolution resolution,
    required ResolutionSchedule newSchedule,
    required ResolutionAuditEvent auditEvent,
  });

  /// Atomically transitions resolution to `paused`, inserts [pauseRecord], and
  /// appends [auditEvent].
  Future<void> applyPause({
    required Resolution resolution,
    required ResolutionPauseRecord pauseRecord,
    required ResolutionAuditEvent auditEvent,
  });

  /// Atomically transitions resolution to `active`, closes [closedPause],
  /// optionally inserts [newSchedule], and appends [auditEvent].
  Future<void> applyResume({
    required Resolution resolution,
    required ResolutionPauseRecord closedPause,
    ResolutionSchedule? newSchedule,
    required ResolutionAuditEvent auditEvent,
  });

  /// Atomically applies `completed`, `not_achieved`, `archived`, or `unarchived`,
  /// optionally closing an open pause record, and appends [auditEvent].
  Future<void> applyLifecycleTransition({
    required Resolution resolution,
    ResolutionPauseRecord? closedPause,
    required ResolutionAuditEvent auditEvent,
  });

  /// Restricted by `BR-20` to `draft` or `archived` resolutions only.
  Future<void> hardDelete(String resolutionId);

  Future<List<ResolutionSchedule>> getSchedules(String resolutionId);
  Future<ResolutionSchedule?> getCurrentSchedule(String resolutionId);

  Future<List<ResolutionMilestone>> getMilestones(String resolutionId);
  Future<ResolutionMilestone?> getMilestoneById(String milestoneId);
  Future<void> updateMilestone(ResolutionMilestone milestone);

  Future<List<ResolutionPauseRecord>> getPauseHistory(String resolutionId);
  Future<ResolutionPauseRecord?> getOpenPause(String resolutionId);

  Future<List<ResolutionAuditEvent>> getAuditEvents(String resolutionId);

  Future<List<TargetProgressEntry>> getTargetProgressLogs(String resolutionId);

  /// Records a manual or adjustment entry and recomputes `achievedValue` atomically.
  Future<double> recordTargetProgress(TargetProgressEntry entry);

  /// Idempotently creates or updates an activity-linked target progress row
  /// (setting `deltaValue = 0.0` on undo/reversal and updating prior log
  /// attribution across [priorTaskActivityLogIds]) and recomputes `achievedValue`
  /// atomically.
  Future<double> syncActivityTargetProgress({
    required String entryId,
    required String resolutionId,
    required String activityLogId,
    required double deltaValue,
    required LocalDate loggedLocalDate,
    required int nowUtcMillis,
    String? note,
    List<String> priorTaskActivityLogIds = const [],
  });

  /// Appends a compensating adjustment entry reversing [entryId] (preventing
  /// double-reversal) and recomputes `achievedValue` atomically.
  Future<double> reverseTargetProgressEntry({
    required String entryId,
    required String reversalId,
    required LocalDate loggedLocalDate,
    required int nowUtcMillis,
    String? note,
  });
}
