import 'package:timezone/timezone.dart' as tz;

import '../../../../core/utils/local_date.dart';
import '../entities/notification_plan_models.dart';
import '../entities/notification_preferences.dart';
import 'notification_digest.dart';
import 'notification_fingerprint.dart';
import 'notification_id_generator.dart';
import 'notification_quiet_hours_policy.dart';

/// Validated candidate ready for quiet-hours evaluation and descriptor build.
final class PreparedNotificationCandidate {
  const PreparedNotificationCandidate({
    required this.logicalOccurrenceDate,
    required this.logicalVariant,
    required this.scheduleSignature,
    required this.originalLocalOccurrence,
  });

  final LocalDate logicalOccurrenceDate;
  final String logicalVariant;
  final String scheduleSignature;
  final tz.TZDateTime originalLocalOccurrence;
}

/// Pure outcome of validating and resolving one [NotificationPlanCandidate].
final class CandidateResolutionOutcome {
  const CandidateResolutionOutcome.prepared(
    PreparedNotificationCandidate this.prepared,
  ) : diagnostic = null;

  const CandidateResolutionOutcome.rejected(
    NotificationPlanDiagnostic this.diagnostic,
  ) : prepared = null;

  final PreparedNotificationCandidate? prepared;
  final NotificationPlanDiagnostic? diagnostic;
}

/// Validates input candidates and maps each approved category to its original
/// local `tz.TZDateTime` occurrence and schedule signature (`Phase 6.2`).
final class NotificationCandidateResolver {
  const NotificationCandidateResolver({
    NotificationTimezoneResolver timezoneResolver =
        const TzNotificationTimezoneResolver(),
  }) : _timezoneResolver = timezoneResolver;

  static const int minOffsetMinutes = -1440;
  static const int maxOffsetMinutes = 1440;

  final NotificationTimezoneResolver _timezoneResolver;

  CandidateResolutionOutcome resolve(NotificationPlanCandidate candidate) {
    if (!_isValidToken(
          candidate.sourceId,
          NotificationLogicalIdentity.maxSourceIdLength,
        ) ||
        candidate.slotIndex < 0) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(
          NotificationPlanDiagnosticCode.invalidSchedule,
          candidate,
          detailCode: 'invalid_source_or_slot',
        ),
      );
    }

    final location = _timezoneResolver.resolveLocation(candidate.ianaTimezone);
    if (location == null) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(
          NotificationPlanDiagnosticCode.invalidTimezone,
          candidate,
          detailCode: 'unknown_iana_timezone',
        ),
      );
    }

    return switch (candidate) {
      ResolutionReminderPlanCandidate() => _resolveRecurring(
        candidate: candidate,
        isActive: candidate.isResolutionActive,
        remindersEnabled: candidate.remindersEnabled,
        isTaskSuppressed: candidate.isTaskSuppressed,
        occurrenceDate: candidate.occurrenceDate,
        preferredTimeMinutes: candidate.preferredTimeMinutes,
        reminderOffsetMinutes: candidate.reminderOffsetMinutes,
        scheduleSignature: candidate.scheduleSignature,
        secondaryId: candidate.scheduleId,
        location: location,
      ),
      HabitReminderPlanCandidate() => _resolveRecurring(
        candidate: candidate,
        isActive: candidate.isHabitActive,
        remindersEnabled: candidate.remindersEnabled,
        isTaskSuppressed: candidate.isTaskSuppressed,
        occurrenceDate: candidate.occurrenceDate,
        preferredTimeMinutes: candidate.preferredTimeMinutes,
        reminderOffsetMinutes: candidate.reminderOffsetMinutes,
        scheduleSignature: candidate.scheduleSignature,
        secondaryId: null,
        location: location,
      ),
      ResolutionDeadlinePlanCandidate() => _resolveDeadline(
        candidate: candidate,
        location: location,
      ),
      PauseResumeNudgePlanCandidate() => _resolvePauseNudge(
        candidate: candidate,
        location: location,
      ),
    };
  }

  CandidateResolutionOutcome _resolveRecurring({
    required NotificationPlanCandidate candidate,
    required bool isActive,
    required bool remindersEnabled,
    required bool isTaskSuppressed,
    required LocalDate occurrenceDate,
    required int? preferredTimeMinutes,
    required int reminderOffsetMinutes,
    required String? scheduleSignature,
    required String? secondaryId,
    required tz.Location location,
  }) {
    if (!isActive) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(
          NotificationPlanDiagnosticCode.sourceInactive,
          candidate,
          occurrenceDate: occurrenceDate,
        ),
      );
    }
    if (!remindersEnabled) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(
          NotificationPlanDiagnosticCode.remindersDisabled,
          candidate,
          occurrenceDate: occurrenceDate,
        ),
      );
    }
    if (isTaskSuppressed) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(
          NotificationPlanDiagnosticCode.taskSuppressed,
          candidate,
          occurrenceDate: occurrenceDate,
        ),
      );
    }
    if (secondaryId != null &&
        !_isValidToken(
          secondaryId,
          NotificationFingerprintInput.maxScheduleSignatureLength,
        )) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(
          NotificationPlanDiagnosticCode.invalidSchedule,
          candidate,
          occurrenceDate: occurrenceDate,
          detailCode: 'invalid_schedule_id',
        ),
      );
    }
    if (!NotificationPreferences.isValidMinuteOfDay(preferredTimeMinutes) ||
        reminderOffsetMinutes < minOffsetMinutes ||
        reminderOffsetMinutes > maxOffsetMinutes) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(
          NotificationPlanDiagnosticCode.invalidSchedule,
          candidate,
          occurrenceDate: occurrenceDate,
          detailCode: 'invalid_time_or_offset',
        ),
      );
    }

    final effectiveSignature =
        scheduleSignature ??
        '${secondaryId ?? 'habit'}:$preferredTimeMinutes:$reminderOffsetMinutes';
    if (!_isValidToken(
      effectiveSignature,
      NotificationFingerprintInput.maxScheduleSignatureLength,
    )) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(
          NotificationPlanDiagnosticCode.invalidSchedule,
          candidate,
          occurrenceDate: occurrenceDate,
          detailCode: 'invalid_schedule_signature',
        ),
      );
    }

    final baseLocal = _timezoneResolver.localWallClock(
      location,
      occurrenceDate,
      preferredTimeMinutes!,
    );
    final originalLocal = reminderOffsetMinutes == 0
        ? baseLocal
        : _timezoneResolver.fromUtcMillis(
            location,
            baseLocal.millisecondsSinceEpoch + reminderOffsetMinutes * 60000,
          );

    return CandidateResolutionOutcome.prepared(
      PreparedNotificationCandidate(
        logicalOccurrenceDate: occurrenceDate,
        logicalVariant: NotificationLogicalIdentity.defaultLogicalVariant,
        scheduleSignature: effectiveSignature,
        originalLocalOccurrence: originalLocal,
      ),
    );
  }

  CandidateResolutionOutcome _resolveDeadline({
    required ResolutionDeadlinePlanCandidate candidate,
    required tz.Location location,
  }) {
    if (!candidate.isResolutionActive) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(NotificationPlanDiagnosticCode.sourceInactive, candidate),
      );
    }
    final leadDays = candidate.deadlineReminderDaysBefore;
    if (leadDays == null) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(
          NotificationPlanDiagnosticCode.remindersDisabled,
          candidate,
        ),
      );
    }
    if (leadDays < 0 ||
        !NotificationPreferences.isValidMinuteOfDay(
          candidate.reminderTimeMinutes,
        ) ||
        !_isValidToken(
          candidate.logicalVariant,
          NotificationLogicalIdentity.maxVariantLength,
        )) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(
          NotificationPlanDiagnosticCode.invalidSchedule,
          candidate,
          detailCode: 'invalid_deadline_config',
        ),
      );
    }

    final triggerDate = candidate.targetEndDate.addDays(-leadDays);
    final reminderMinutes = candidate.reminderTimeMinutes!;
    final signature =
        candidate.scheduleSignature ??
        'deadline:${candidate.targetEndDate.toIsoString()}:$leadDays:$reminderMinutes';
    if (!_isValidToken(
      signature,
      NotificationFingerprintInput.maxScheduleSignatureLength,
    )) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(
          NotificationPlanDiagnosticCode.invalidSchedule,
          candidate,
          occurrenceDate: triggerDate,
          detailCode: 'invalid_schedule_signature',
        ),
      );
    }

    return CandidateResolutionOutcome.prepared(
      PreparedNotificationCandidate(
        logicalOccurrenceDate: triggerDate,
        logicalVariant: candidate.logicalVariant,
        scheduleSignature: signature,
        originalLocalOccurrence: _timezoneResolver.localWallClock(
          location,
          triggerDate,
          reminderMinutes,
        ),
      ),
    );
  }

  CandidateResolutionOutcome _resolvePauseNudge({
    required PauseResumeNudgePlanCandidate candidate,
    required tz.Location location,
  }) {
    if (!candidate.isResolutionPaused || !candidate.isPauseOpen) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(NotificationPlanDiagnosticCode.sourceInactive, candidate),
      );
    }
    final nudgeUtcMillis = candidate.resumeNudgeAtUtcMillis;
    if (nudgeUtcMillis == null) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(
          NotificationPlanDiagnosticCode.remindersDisabled,
          candidate,
        ),
      );
    }
    if (nudgeUtcMillis <= 0 ||
        !_isValidToken(
          candidate.pauseRecordId,
          NotificationFingerprintInput.maxScheduleSignatureLength,
        ) ||
        !_isValidToken(
          candidate.logicalVariant,
          NotificationLogicalIdentity.maxVariantLength,
        )) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(
          NotificationPlanDiagnosticCode.invalidSchedule,
          candidate,
          detailCode: 'invalid_pause_nudge_config',
        ),
      );
    }

    final utcDate = LocalDate.fromDateTime(
      DateTime.fromMillisecondsSinceEpoch(nudgeUtcMillis, isUtc: true),
    );
    final originalLocal = _timezoneResolver.fromUtcMillis(
      location,
      nudgeUtcMillis,
    );
    final signature = 'pause:${candidate.pauseRecordId}:$nudgeUtcMillis';
    if (!_isValidToken(
      signature,
      NotificationFingerprintInput.maxScheduleSignatureLength,
    )) {
      return CandidateResolutionOutcome.rejected(
        _diagnostic(
          NotificationPlanDiagnosticCode.invalidSchedule,
          candidate,
          occurrenceDate: utcDate,
          detailCode: 'invalid_schedule_signature',
        ),
      );
    }

    return CandidateResolutionOutcome.prepared(
      PreparedNotificationCandidate(
        logicalOccurrenceDate: utcDate,
        logicalVariant: candidate.logicalVariant,
        scheduleSignature: signature,
        originalLocalOccurrence: originalLocal,
      ),
    );
  }

  static bool _isValidToken(String value, int maxLength) {
    final trimmed = value.trim();
    return trimmed.isNotEmpty &&
        trimmed == value &&
        value.length <= maxLength &&
        !NotificationDigest.containsControlCharacters(value);
  }

  static NotificationPlanDiagnostic _diagnostic(
    NotificationPlanDiagnosticCode code,
    NotificationPlanCandidate candidate, {
    LocalDate? occurrenceDate,
    String? detailCode,
  }) {
    return NotificationPlanDiagnostic(
      code: code,
      category: candidate.category,
      sourceType: candidate.sourceType,
      sourceId: candidate.sourceId,
      logicalOccurrenceDate: occurrenceDate,
      slotIndex: candidate.slotIndex,
      detailCode: detailCode,
    );
  }
}
