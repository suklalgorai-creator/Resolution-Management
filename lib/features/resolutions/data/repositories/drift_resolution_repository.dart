import '../../../../core/utils/local_date.dart';
import '../../domain/entities/resolution.dart';
import '../../domain/entities/resolution_audit_event.dart';
import '../../domain/entities/resolution_milestone.dart';
import '../../domain/entities/resolution_pause_record.dart';
import '../../domain/entities/resolution_schedule.dart';
import '../../domain/entities/target_progress_entry.dart';
import '../../domain/exceptions/domain_exceptions.dart';
import '../../domain/repositories/resolution_repository.dart';
import '../datasources/resolution_local_datasource.dart';
import '../mappers/resolution_mappers.dart';

/// Drift/SQLite-backed implementation of [ResolutionRepository].
class DriftResolutionRepository implements ResolutionRepository {
  const DriftResolutionRepository(this._localDataSource);

  final ResolutionLocalDataSource _localDataSource;

  @override
  Stream<List<Resolution>> watchByStatuses(Set<ResolutionStatus> statuses) {
    if (statuses.isEmpty) return Stream.value(const []);
    final keys = statuses.map((s) => s.storageKey).toSet();
    return _localDataSource
        .watchByStatuses(keys)
        .map((rows) => rows.map((r) => r.toDomain()).toList(growable: false));
  }

  @override
  Future<List<Resolution>> getByStatuses(Set<ResolutionStatus> statuses) async {
    if (statuses.isEmpty) return const [];
    final keys = statuses.map((s) => s.storageKey).toSet();
    final rows = await _localDataSource.getByStatuses(keys);
    return rows.map((r) => r.toDomain()).toList(growable: false);
  }

  @override
  Future<Resolution?> getById(String id) async {
    final row = await _localDataSource.getResolutionById(id);
    return row?.toDomain();
  }

  @override
  Future<void> saveResolution({
    required Resolution resolution,
    ResolutionSchedule? initialSchedule,
    List<ResolutionMilestone> milestones = const [],
    TargetProgressEntry? initialTargetProgress,
    ResolutionAuditEvent? auditEvent,
  }) {
    return _localDataSource.upsertResolutionWithChildren(
      resolution: resolution.toCompanion(),
      initialSchedule: initialSchedule?.toCompanion(),
      milestones: milestones
          .map((m) => m.toCompanion())
          .toList(growable: false),
      initialTargetProgress: initialTargetProgress?.toCompanion(),
      auditEvent: auditEvent?.toCompanion(),
    );
  }

  @override
  Future<void> updateResolution({
    required Resolution resolution,
    ResolutionAuditEvent? auditEvent,
  }) {
    return _localDataSource.updateResolutionAndLog(
      resolution: resolution.toCompanion(),
      auditEvent: auditEvent?.toCompanion(),
    );
  }

  @override
  Future<void> applyScheduleVersion({
    required Resolution resolution,
    required ResolutionSchedule newSchedule,
    required ResolutionAuditEvent auditEvent,
  }) {
    return _localDataSource.applyScheduleVersion(
      resolution: resolution.toCompanion(),
      newSchedule: newSchedule.toCompanion(),
      auditEvent: auditEvent.toCompanion(),
    );
  }

  @override
  Future<void> applyPause({
    required Resolution resolution,
    required ResolutionPauseRecord pauseRecord,
    required ResolutionAuditEvent auditEvent,
  }) {
    return _localDataSource.applyPause(
      resolution: resolution.toCompanion(),
      pauseRecord: pauseRecord.toCompanion(),
      auditEvent: auditEvent.toCompanion(),
    );
  }

  @override
  Future<void> applyResume({
    required Resolution resolution,
    required ResolutionPauseRecord closedPause,
    ResolutionSchedule? newSchedule,
    required ResolutionAuditEvent auditEvent,
  }) {
    return _localDataSource.applyResume(
      resolution: resolution.toCompanion(),
      closedPause: closedPause.toCompanion(),
      newSchedule: newSchedule?.toCompanion(),
      auditEvent: auditEvent.toCompanion(),
    );
  }

  @override
  Future<void> applyLifecycleTransition({
    required Resolution resolution,
    ResolutionPauseRecord? closedPause,
    required ResolutionAuditEvent auditEvent,
  }) {
    return _localDataSource.applyLifecycleTransition(
      resolution: resolution.toCompanion(),
      closedPause: closedPause?.toCompanion(),
      auditEvent: auditEvent.toCompanion(),
    );
  }

  @override
  Future<void> hardDelete(String resolutionId) async {
    final row = await _localDataSource.getResolutionById(resolutionId);
    if (row == null) {
      throw ResolutionNotFoundException(
        'Resolution $resolutionId does not exist.',
      );
    }
    final status = ResolutionStatus.fromStorageKey(row.status);
    // BR-20: Only drafts or archived resolutions may be permanently deleted.
    if (status != ResolutionStatus.draft &&
        status != ResolutionStatus.archived) {
      throw InvalidLifecycleTransitionException(
        'Cannot hard-delete a resolution in status "${status.storageKey}". '
        'Archive it first.',
      );
    }
    await _localDataSource.deleteResolutionHard(resolutionId);
  }

  @override
  Future<List<ResolutionSchedule>> getSchedules(String resolutionId) async {
    final rows = await _localDataSource.getSchedules(resolutionId);
    return rows.map((r) => r.toDomain()).toList(growable: false);
  }

  @override
  Future<ResolutionSchedule?> getCurrentSchedule(String resolutionId) async {
    final row = await _localDataSource.getCurrentSchedule(resolutionId);
    return row?.toDomain();
  }

  @override
  Future<List<ResolutionMilestone>> getMilestones(String resolutionId) async {
    final rows = await _localDataSource.getMilestones(resolutionId);
    return rows.map((r) => r.toDomain()).toList(growable: false);
  }

  @override
  Future<ResolutionMilestone?> getMilestoneById(String milestoneId) async {
    final row = await _localDataSource.getMilestoneById(milestoneId);
    return row?.toDomain();
  }

  @override
  Future<void> updateMilestone(ResolutionMilestone milestone) {
    return _localDataSource.upsertMilestone(milestone.toCompanion());
  }

  @override
  Future<List<ResolutionPauseRecord>> getPauseHistory(
    String resolutionId,
  ) async {
    final rows = await _localDataSource.getPauseHistory(resolutionId);
    return rows.map((r) => r.toDomain()).toList(growable: false);
  }

  @override
  Future<ResolutionPauseRecord?> getOpenPause(String resolutionId) async {
    final row = await _localDataSource.getOpenPause(resolutionId);
    return row?.toDomain();
  }

  @override
  Future<List<ResolutionAuditEvent>> getAuditEvents(String resolutionId) async {
    final rows = await _localDataSource.getAuditEvents(resolutionId);
    return rows.map((r) => r.toDomain()).toList(growable: false);
  }

  @override
  Future<List<TargetProgressEntry>> getTargetProgressLogs(
    String resolutionId,
  ) async {
    final rows = await _localDataSource.getTargetProgressLogs(resolutionId);
    return rows.map((r) => r.toDomain()).toList(growable: false);
  }

  @override
  Future<double> recordTargetProgress(TargetProgressEntry entry) {
    return _localDataSource.insertTargetProgressAndRecompute(
      entry.toCompanion(),
      entry.resolutionId,
    );
  }

  @override
  Future<double> syncActivityTargetProgress({
    required String entryId,
    required String resolutionId,
    required String activityLogId,
    required double deltaValue,
    required LocalDate loggedLocalDate,
    required int nowUtcMillis,
    String? note,
    List<String> priorTaskActivityLogIds = const [],
  }) {
    return _localDataSource.syncActivityTargetProgress(
      entryId: entryId,
      resolutionId: resolutionId,
      activityLogId: activityLogId,
      deltaValue: deltaValue,
      loggedLocalDate: loggedLocalDate.toIsoString(),
      nowUtcMillis: nowUtcMillis,
      note: note,
      priorTaskActivityLogIds: priorTaskActivityLogIds,
    );
  }

  @override
  Future<double> reverseTargetProgressEntry({
    required String entryId,
    required String reversalId,
    required LocalDate loggedLocalDate,
    required int nowUtcMillis,
    String? note,
  }) {
    return _localDataSource.reverseTargetProgressEntry(
      entryId: entryId,
      reversalId: reversalId,
      loggedLocalDate: loggedLocalDate.toIsoString(),
      nowUtcMillis: nowUtcMillis,
      note: note,
    );
  }
}
