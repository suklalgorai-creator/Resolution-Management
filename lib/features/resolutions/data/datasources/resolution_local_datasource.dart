import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/local_date.dart';
import '../../domain/exceptions/domain_exceptions.dart';

/// Encapsulates Drift queries and transactions for Resolution persistence.
class ResolutionLocalDataSource {
  const ResolutionLocalDataSource(this._db);

  final AppDatabase _db;

  Stream<List<ResolutionRow>> watchByStatuses(Set<String> statusKeys) {
    final query = _db.select(_db.resolutions)
      ..where((t) => t.deletedAt.isNull() & t.status.isIn(statusKeys))
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
    return query.watch();
  }

  Future<List<ResolutionRow>> getByStatuses(Set<String> statusKeys) {
    final query = _db.select(_db.resolutions)
      ..where((t) => t.deletedAt.isNull() & t.status.isIn(statusKeys))
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
    return query.get();
  }

  Future<ResolutionRow?> getResolutionById(String id) {
    final query = _db.select(_db.resolutions)
      ..where((t) => t.id.equals(id) & t.deletedAt.isNull());
    return query.getSingleOrNull();
  }

  Future<void> upsertResolutionWithChildren({
    required ResolutionsCompanion resolution,
    ResolutionSchedulesCompanion? initialSchedule,
    List<ResolutionMilestonesCompanion> milestones = const [],
    TargetProgressLogsCompanion? initialTargetProgress,
    ResolutionAuditEventsCompanion? auditEvent,
  }) {
    return _db.transaction(() async {
      await _db.into(_db.resolutions).insertOnConflictUpdate(resolution);
      if (initialSchedule != null) {
        await _db
            .into(_db.resolutionSchedules)
            .insertOnConflictUpdate(initialSchedule);
      }
      if (milestones.isNotEmpty) {
        for (final milestone in milestones) {
          await _db
              .into(_db.resolutionMilestones)
              .insertOnConflictUpdate(milestone);
        }
      }
      if (initialTargetProgress != null) {
        await _db.into(_db.targetProgressLogs).insert(initialTargetProgress);
      }
      if (auditEvent != null) {
        await _db.into(_db.resolutionAuditEvents).insert(auditEvent);
      }
    });
  }

  Future<void> updateResolutionAndLog({
    required ResolutionsCompanion resolution,
    ResolutionAuditEventsCompanion? auditEvent,
  }) {
    return _db.transaction(() async {
      await _db.into(_db.resolutions).insertOnConflictUpdate(resolution);
      if (auditEvent != null) {
        await _db.into(_db.resolutionAuditEvents).insert(auditEvent);
      }
    });
  }

  Future<void> applyScheduleVersion({
    required ResolutionsCompanion resolution,
    required ResolutionSchedulesCompanion newSchedule,
    required ResolutionAuditEventsCompanion auditEvent,
  }) {
    return _db.transaction(() async {
      await _db.into(_db.resolutions).insertOnConflictUpdate(resolution);
      await _upsertEffectiveSchedule(
        resolutionId: resolution.id.value,
        newSchedule: newSchedule,
      );
      await _db.into(_db.resolutionAuditEvents).insert(auditEvent);
    });
  }

  Future<void> applyPause({
    required ResolutionsCompanion resolution,
    required ResolutionPauseHistoryCompanion pauseRecord,
    required ResolutionAuditEventsCompanion auditEvent,
  }) {
    return _db.transaction(() async {
      await _db.into(_db.resolutions).insertOnConflictUpdate(resolution);
      await _db.into(_db.resolutionPauseHistory).insert(pauseRecord);
      await _db.into(_db.resolutionAuditEvents).insert(auditEvent);
    });
  }

  Future<void> applyResume({
    required ResolutionsCompanion resolution,
    required ResolutionPauseHistoryCompanion closedPause,
    ResolutionSchedulesCompanion? newSchedule,
    required ResolutionAuditEventsCompanion auditEvent,
  }) {
    return _db.transaction(() async {
      await _db.into(_db.resolutions).insertOnConflictUpdate(resolution);
      await _db
          .into(_db.resolutionPauseHistory)
          .insertOnConflictUpdate(closedPause);
      if (newSchedule != null) {
        await _upsertEffectiveSchedule(
          resolutionId: resolution.id.value,
          newSchedule: newSchedule,
        );
      }
      await _db.into(_db.resolutionAuditEvents).insert(auditEvent);
    });
  }

  Future<void> applyLifecycleTransition({
    required ResolutionsCompanion resolution,
    ResolutionPauseHistoryCompanion? closedPause,
    required ResolutionAuditEventsCompanion auditEvent,
  }) {
    return _db.transaction(() async {
      await _db.into(_db.resolutions).insertOnConflictUpdate(resolution);
      if (closedPause != null) {
        await _db
            .into(_db.resolutionPauseHistory)
            .insertOnConflictUpdate(closedPause);
      }
      await _db.into(_db.resolutionAuditEvents).insert(auditEvent);
    });
  }

  Future<void> _upsertEffectiveSchedule({
    required String resolutionId,
    required ResolutionSchedulesCompanion newSchedule,
  }) async {
    final newEffectiveFrom = LocalDate.parse(newSchedule.effectiveFrom.value);
    final openSchedule = await getCurrentSchedule(resolutionId);
    if (openSchedule != null) {
      final openEffectiveFrom = LocalDate.parse(openSchedule.effectiveFrom);
      if (openEffectiveFrom < newEffectiveFrom) {
        final closeDate = newEffectiveFrom.addDays(-1).toIsoString();
        await (_db.update(_db.resolutionSchedules)
              ..where((t) => t.id.equals(openSchedule.id)))
            .write(ResolutionSchedulesCompanion(effectiveTo: Value(closeDate)));
      } else {
        // Same-day or future-dated un-elapsed open schedule is replaced in-place
        // so `uq_schedule_current` and `effective_to >= effective_from` hold.
        await (_db.delete(
          _db.resolutionSchedules,
        )..where((t) => t.id.equals(openSchedule.id))).go();
      }
    }
    await _db.into(_db.resolutionSchedules).insert(newSchedule);
  }

  Future<int> deleteResolutionHard(String id) {
    return (_db.delete(_db.resolutions)..where((t) => t.id.equals(id))).go();
  }

  Future<List<ResolutionScheduleRow>> getSchedules(String resolutionId) {
    return (_db.select(_db.resolutionSchedules)
          ..where((t) => t.resolutionId.equals(resolutionId))
          ..orderBy([(t) => OrderingTerm.asc(t.effectiveFrom)]))
        .get();
  }

  Future<ResolutionScheduleRow?> getCurrentSchedule(String resolutionId) {
    return (_db.select(_db.resolutionSchedules)..where(
          (t) => t.resolutionId.equals(resolutionId) & t.effectiveTo.isNull(),
        ))
        .getSingleOrNull();
  }

  Future<List<ResolutionMilestoneRow>> getMilestones(String resolutionId) {
    return (_db.select(_db.resolutionMilestones)
          ..where((t) => t.resolutionId.equals(resolutionId))
          ..orderBy([(t) => OrderingTerm.asc(t.sequence)]))
        .get();
  }

  Future<ResolutionMilestoneRow?> getMilestoneById(String milestoneId) {
    return (_db.select(
      _db.resolutionMilestones,
    )..where((t) => t.id.equals(milestoneId))).getSingleOrNull();
  }

  Future<void> upsertMilestone(ResolutionMilestonesCompanion milestone) {
    return _db.into(_db.resolutionMilestones).insertOnConflictUpdate(milestone);
  }

  Future<List<ResolutionPauseRow>> getPauseHistory(String resolutionId) {
    return (_db.select(_db.resolutionPauseHistory)
          ..where((t) => t.resolutionId.equals(resolutionId))
          ..orderBy([(t) => OrderingTerm.asc(t.pausedAt)]))
        .get();
  }

  Future<ResolutionPauseRow?> getOpenPause(String resolutionId) {
    return (_db.select(_db.resolutionPauseHistory)..where(
          (t) => t.resolutionId.equals(resolutionId) & t.resumedAt.isNull(),
        ))
        .getSingleOrNull();
  }

  Future<List<ResolutionAuditEventRow>> getAuditEvents(String resolutionId) {
    return (_db.select(_db.resolutionAuditEvents)
          ..where((t) => t.resolutionId.equals(resolutionId))
          ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]))
        .get();
  }

  Future<List<TargetProgressLogRow>> getTargetProgressLogs(
    String resolutionId,
  ) {
    return (_db.select(_db.targetProgressLogs)
          ..where((t) => t.resolutionId.equals(resolutionId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Future<double> insertTargetProgressAndRecompute(
    TargetProgressLogsCompanion entry,
    String resolutionId,
  ) {
    return _db.transaction(() async {
      await _db.into(_db.targetProgressLogs).insert(entry);
      return _recomputeAchievedValue(resolutionId);
    });
  }

  Future<double> syncActivityTargetProgress({
    required String entryId,
    required String resolutionId,
    required String activityLogId,
    required double deltaValue,
    required String loggedLocalDate,
    required int nowUtcMillis,
    String? note,
    List<String> priorTaskActivityLogIds = const [],
  }) {
    return _db.transaction(() async {
      var existing =
          await (_db.select(_db.targetProgressLogs)
                ..where((t) => t.sourceActivityLogId.equals(activityLogId)))
              .getSingleOrNull();

      if (existing == null && priorTaskActivityLogIds.isNotEmpty) {
        final priorMatches =
            await (_db.select(_db.targetProgressLogs)..where(
                  (t) => t.sourceActivityLogId.isIn(priorTaskActivityLogIds),
                ))
                .get();
        if (priorMatches.isNotEmpty) {
          existing = priorMatches.first;
        }
      }

      if (existing == null) {
        if (deltaValue == 0.0) {
          return _recomputeAchievedValue(resolutionId);
        }
        await _db
            .into(_db.targetProgressLogs)
            .insert(
              TargetProgressLogsCompanion.insert(
                id: entryId,
                resolutionId: resolutionId,
                deltaValue: deltaValue,
                sourceType: 'daily_task',
                sourceActivityLogId: Value(activityLogId),
                loggedLocalDate: loggedLocalDate,
                note: Value(note),
                createdAt: nowUtcMillis,
              ),
            );
      } else {
        await (_db.update(
          _db.targetProgressLogs,
        )..where((t) => t.id.equals(existing!.id))).write(
          TargetProgressLogsCompanion(
            sourceActivityLogId: Value(activityLogId),
            deltaValue: Value(deltaValue),
            loggedLocalDate: Value(loggedLocalDate),
            note: Value(note),
          ),
        );
      }

      return _recomputeAchievedValue(resolutionId);
    });
  }

  Future<double> reverseTargetProgressEntry({
    required String entryId,
    required String reversalId,
    required String loggedLocalDate,
    required int nowUtcMillis,
    String? note,
  }) {
    return _db.transaction(() async {
      final original = await (_db.select(
        _db.targetProgressLogs,
      )..where((t) => t.id.equals(entryId))).getSingleOrNull();
      if (original == null) {
        throw ResolutionNotFoundException(
          'Target progress entry $entryId not found.',
        );
      }
      if (original.sourceType == 'adjustment' &&
          (original.note?.startsWith('reversal:') ?? false)) {
        throw const DomainValidationException(
          'Cannot reverse a reversal adjustment entry.',
        );
      }

      final prefix = 'reversal:$entryId';
      final existingReversal =
          await (_db.select(_db.targetProgressLogs)..where(
                (t) =>
                    t.resolutionId.equals(original.resolutionId) &
                    t.sourceType.equals('adjustment') &
                    t.note.like('$prefix%'),
              ))
              .getSingleOrNull();
      if (existingReversal != null) {
        throw DomainValidationException(
          'Target progress entry $entryId has already been reversed.',
        );
      }

      final reversalNote = (note != null && note.isNotEmpty)
          ? '$prefix ($note)'
          : prefix;

      await _db
          .into(_db.targetProgressLogs)
          .insert(
            TargetProgressLogsCompanion.insert(
              id: reversalId,
              resolutionId: original.resolutionId,
              deltaValue: -original.deltaValue,
              sourceType: 'adjustment',
              loggedLocalDate: loggedLocalDate,
              note: Value(reversalNote),
              createdAt: nowUtcMillis,
            ),
          );

      return _recomputeAchievedValue(original.resolutionId);
    });
  }

  Future<double> _recomputeAchievedValue(String resolutionId) async {
    final sumExpr = _db.targetProgressLogs.deltaValue.sum();
    final query = _db.selectOnly(_db.targetProgressLogs)
      ..addColumns([sumExpr])
      ..where(_db.targetProgressLogs.resolutionId.equals(resolutionId));
    final row = await query.getSingle();
    final total = math.max(0.0, row.read(sumExpr) ?? 0.0);

    await (_db.update(_db.resolutions)..where((t) => t.id.equals(resolutionId)))
        .write(ResolutionsCompanion(achievedValue: Value(total)));

    return total;
  }
}
