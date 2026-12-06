import '../../../../core/utils/clock.dart';
import '../entities/desired_notification.dart';
import '../entities/notification_plan_models.dart';
import '../entities/notification_preferences.dart';
import 'notification_candidate_resolver.dart';
import 'notification_fingerprint.dart';
import 'notification_id_generator.dart';
import 'notification_payload_codec.dart';
import 'notification_quiet_hours_policy.dart';

/// Pure deterministic planner converting validated domain candidate inputs and
/// preferences into immutable [DesiredNotification] descriptors (`Phase 6.2`).
final class NotificationPlanner {
  NotificationPlanner({
    required AppClock clock,
    NotificationTimezoneResolver timezoneResolver =
        const TzNotificationTimezoneResolver(),
    NotificationCandidateResolver? candidateResolver,
    NotificationIdGenerator idGenerator = const NotificationIdGenerator(),
    NotificationFingerprint fingerprintGenerator =
        const NotificationFingerprint(),
    NotificationPayloadCodec payloadCodec = const NotificationPayloadCodec(),
    NotificationQuietHoursPolicy quietHoursPolicy =
        const NotificationQuietHoursPolicy(),
  }) : _clock = clock,
       _timezoneResolver = timezoneResolver,
       _candidateResolver =
           candidateResolver ??
           NotificationCandidateResolver(timezoneResolver: timezoneResolver),
       _idGenerator = idGenerator,
       _fingerprintGenerator = fingerprintGenerator,
       _payloadCodec = payloadCodec,
       _quietHoursPolicy = quietHoursPolicy;

  final AppClock _clock;
  final NotificationTimezoneResolver _timezoneResolver;
  final NotificationCandidateResolver _candidateResolver;
  final NotificationIdGenerator _idGenerator;
  final NotificationFingerprint _fingerprintGenerator;
  final NotificationPayloadCodec _payloadCodec;
  final NotificationQuietHoursPolicy _quietHoursPolicy;

  NotificationPlanResult plan({
    required List<NotificationPlanCandidate> candidates,
    required NotificationPreferences preferences,
  }) {
    preferences.validateOrThrow();
    if (!preferences.notificationsEnabled) {
      return NotificationPlanResult(
        desiredNotifications: const <DesiredNotification>[],
        diagnostics: const <NotificationPlanDiagnostic>[
          NotificationPlanDiagnostic(
            code: NotificationPlanDiagnosticCode.globallyDisabled,
            detailCode: 'notifications_disabled',
          ),
        ],
      );
    }

    final nowUtcMillis = _clock.nowUtc().millisecondsSinceEpoch;
    final diagnostics = <NotificationPlanDiagnostic>[];
    final plannedById = <int, DesiredNotification>{};
    final identityById = <int, NotificationLogicalIdentity>{};
    final seenIdentities = <NotificationLogicalIdentity>{};
    final collidedIds = <int>{};

    for (final candidate in candidates) {
      final resolutionOutcome = _candidateResolver.resolve(candidate);
      final prepared = resolutionOutcome.prepared;
      if (prepared == null) {
        diagnostics.add(resolutionOutcome.diagnostic!);
        continue;
      }

      final quietResolution = _quietHoursPolicy.resolve(
        originalLocalOccurrence: prepared.originalLocalOccurrence,
        preferences: preferences,
        timezoneResolver: _timezoneResolver,
      );

      if (quietResolution.fireAtUtcMillis <= nowUtcMillis) {
        diagnostics.add(
          NotificationPlanDiagnostic(
            code: quietResolution.wasDeferred
                ? NotificationPlanDiagnosticCode.expiredDeferredOccurrence
                : NotificationPlanDiagnosticCode.pastOccurrence,
            category: candidate.category,
            sourceType: candidate.sourceType,
            sourceId: candidate.sourceId,
            logicalOccurrenceDate: prepared.logicalOccurrenceDate,
            slotIndex: candidate.slotIndex,
            detailCode: quietResolution.wasDeferred
                ? 'expired_deferred_occurrence'
                : 'past_occurrence',
          ),
        );
        continue;
      }

      final identity = NotificationLogicalIdentity(
        category: candidate.category,
        sourceType: candidate.sourceType,
        sourceId: candidate.sourceId,
        logicalOccurrenceDate: prepared.logicalOccurrenceDate,
        slotIndex: candidate.slotIndex,
        logicalVariant: prepared.logicalVariant,
      );

      if (!seenIdentities.add(identity)) {
        diagnostics.add(
          NotificationPlanDiagnostic(
            code: NotificationPlanDiagnosticCode.duplicateLogicalNotification,
            category: candidate.category,
            sourceType: candidate.sourceType,
            sourceId: candidate.sourceId,
            logicalOccurrenceDate: prepared.logicalOccurrenceDate,
            slotIndex: candidate.slotIndex,
            detailCode: 'duplicate_logical_identity',
          ),
        );
        continue;
      }

      final token = _idGenerator.generate(identity);
      if (collidedIds.contains(token.notificationId) ||
          identityById.containsKey(token.notificationId)) {
        collidedIds.add(token.notificationId);
        plannedById.remove(token.notificationId);
        diagnostics.add(
          NotificationPlanDiagnostic(
            code: NotificationPlanDiagnosticCode.idCollision,
            category: candidate.category,
            sourceType: candidate.sourceType,
            sourceId: candidate.sourceId,
            logicalOccurrenceDate: prepared.logicalOccurrenceDate,
            slotIndex: candidate.slotIndex,
            detailCode: 'platform_id_collision',
          ),
        );
        continue;
      }

      final fingerprint = _fingerprintGenerator.generate(
        NotificationFingerprintInput(
          category: candidate.category,
          sourceType: candidate.sourceType,
          sourceId: candidate.sourceId,
          logicalOccurrenceDate: prepared.logicalOccurrenceDate,
          slotIndex: candidate.slotIndex,
          intendedFireAtUtcMillis: quietResolution.fireAtUtcMillis,
          ianaTimezone: candidate.ianaTimezone,
          scheduleSignature: prepared.scheduleSignature,
          disposition: quietResolution.disposition,
        ),
      );
      final encodedPayload = _payloadCodec.encode(
        NotificationPayload(
          category: candidate.category,
          logicalKey: token.logicalKey,
          disposition: quietResolution.disposition,
          fingerprint: fingerprint,
        ),
      );

      identityById[token.notificationId] = identity;
      plannedById[token.notificationId] = DesiredNotification(
        notificationId: token.notificationId,
        logicalKey: token.logicalKey,
        category: candidate.category,
        sourceType: candidate.sourceType,
        sourceId: candidate.sourceId,
        logicalOccurrenceDate: prepared.logicalOccurrenceDate,
        slotIndex: candidate.slotIndex,
        intendedFireAtUtcMillis: quietResolution.fireAtUtcMillis,
        ianaTimezone: candidate.ianaTimezone,
        scheduleSignature: prepared.scheduleSignature,
        disposition: quietResolution.disposition,
        fingerprint: fingerprint,
        encodedPayload: encodedPayload,
      );
    }

    final sorted = plannedById.values.toList(growable: false)
      ..sort((a, b) {
        final timeCmp = a.intendedFireAtUtcMillis.compareTo(
          b.intendedFireAtUtcMillis,
        );
        if (timeCmp != 0) {
          return timeCmp;
        }
        final idCmp = a.notificationId.compareTo(b.notificationId);
        return idCmp != 0 ? idCmp : a.logicalKey.compareTo(b.logicalKey);
      });

    return NotificationPlanResult(
      desiredNotifications: sorted,
      diagnostics: diagnostics,
      hasCollisionError: collidedIds.isNotEmpty,
    );
  }
}
