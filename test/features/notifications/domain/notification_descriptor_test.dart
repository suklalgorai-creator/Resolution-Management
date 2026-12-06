import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/desired_notification.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_category.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_channel_spec.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_fingerprint.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_id_generator.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_payload_codec.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

void main() {
  const idGenerator = NotificationIdGenerator();
  const fingerprintGenerator = NotificationFingerprint();
  const codec = NotificationPayloadCodec();

  DesiredNotification buildDescriptor({
    int? notificationId,
    String? logicalKey,
    NotificationCategory category = NotificationCategory.resolutionReminder,
    NotificationSourceType sourceType = NotificationSourceType.resolution,
    String sourceId = 'res-1',
    LocalDate? logicalOccurrenceDate,
    int slotIndex = 0,
    String? channelId,
    int intendedFireAtUtcMillis = 1796544000000,
    String ianaTimezone = 'Asia/Kolkata',
    String scheduleSignature = 'sched-1:540:0',
    NotificationDeliveryDisposition disposition =
        NotificationDeliveryDisposition.scheduled,
    String? fingerprint,
    String? encodedPayload,
    String? title,
    String? body,
  }) {
    final date = logicalOccurrenceDate ?? const LocalDate(2026, 12, 7);
    final token = idGenerator.generate(
      NotificationLogicalIdentity(
        category: category,
        sourceType: category.expectedSourceType,
        sourceId: sourceId.trim().isEmpty ? 'res-1' : sourceId.trim(),
        logicalOccurrenceDate: date,
        slotIndex: slotIndex < 0 ? 0 : slotIndex,
      ),
    );
    final resolvedKey = logicalKey ?? token.logicalKey;
    final resolvedFingerprint =
        fingerprint ??
        fingerprintGenerator.generate(
          NotificationFingerprintInput(
            category: category,
            sourceType: category.expectedSourceType,
            sourceId: sourceId.trim().isEmpty ? 'res-1' : sourceId.trim(),
            logicalOccurrenceDate: date,
            slotIndex: slotIndex < 0 ? 0 : slotIndex,
            intendedFireAtUtcMillis: intendedFireAtUtcMillis <= 0
                ? 1796544000000
                : intendedFireAtUtcMillis,
            ianaTimezone: 'Asia/Kolkata',
            scheduleSignature: 'sched-1:540:0',
            disposition: disposition,
          ),
        );
    final resolvedPayload =
        encodedPayload ??
        codec.encode(
          NotificationPayload(
            category: category,
            logicalKey: resolvedKey,
            disposition: disposition,
            fingerprint: resolvedFingerprint,
          ),
        );

    return DesiredNotification(
      notificationId: notificationId ?? token.notificationId,
      logicalKey: resolvedKey,
      category: category,
      sourceType: sourceType,
      sourceId: sourceId,
      logicalOccurrenceDate: date,
      slotIndex: slotIndex,
      channelId: channelId,
      intendedFireAtUtcMillis: intendedFireAtUtcMillis,
      ianaTimezone: ianaTimezone,
      scheduleSignature: scheduleSignature,
      disposition: disposition,
      fingerprint: resolvedFingerprint,
      encodedPayload: resolvedPayload,
      title: title,
      body: body,
    );
  }

  group('NotificationCategory & DesiredNotification', () {
    test('parses supported categories, source types, and dispositions', () {
      expect(
        NotificationCategory.tryParseStorageKey('resolution_reminder'),
        NotificationCategory.resolutionReminder,
      );
      expect(
        NotificationCategory.tryParseStorageKey('resolution_deadline'),
        NotificationCategory.resolutionDeadline,
      );
      expect(
        NotificationCategory.tryParseStorageKey('habit_reminder'),
        NotificationCategory.habitReminder,
      );
      expect(
        NotificationCategory.tryParseStorageKey('pause_resume_nudge'),
        NotificationCategory.pauseResumeNudge,
      );
      expect(NotificationCategory.tryParseStorageKey('unknown'), isNull);
      expect(NotificationCategory.tryParseStorageKey(null), isNull);

      expect(
        NotificationSourceType.tryParseStorageKey('habit'),
        NotificationSourceType.habit,
      );
      expect(NotificationSourceType.tryParseStorageKey('task'), isNull);
      expect(
        NotificationDeliveryDisposition.tryParseStorageKey('deferred_once'),
        NotificationDeliveryDisposition.deferredOnce,
      );
      expect(
        NotificationDeliveryDisposition.tryParseStorageKey('snoozed'),
        isNull,
      );
    });

    test('constructs immutable descriptor with value equality', () {
      final first = buildDescriptor();
      final second = buildDescriptor();

      expect(first, equals(second));
      expect(first.hashCode, equals(second.hashCode));
      expect(first.channelId, AppNotificationChannels.resolutionsId);
      expect(first.title, NotificationCategory.resolutionReminder.genericTitle);
      expect(first.body, NotificationCategory.resolutionReminder.genericBody);
    });

    test('rejects invalid identifiers, timestamps, timezones, and copy', () {
      expect(
        () => buildDescriptor(notificationId: 0),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => buildDescriptor(notificationId: -5),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => buildDescriptor(sourceId: '   '),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => buildDescriptor(sourceId: 'res\n1'),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => buildDescriptor(slotIndex: -1),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => buildDescriptor(intendedFireAtUtcMillis: 0),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => buildDescriptor(ianaTimezone: 'EST'),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => buildDescriptor(sourceType: NotificationSourceType.habit),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => buildDescriptor(channelId: AppNotificationChannels.habitsId),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => buildDescriptor(title: 'Secret Personal Resolution Title'),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => buildDescriptor(body: 'Secret Private Motivation'),
        throwsA(isA<DomainValidationException>()),
      );
    });
  });
}
