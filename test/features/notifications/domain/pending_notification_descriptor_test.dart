import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_category.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/pending_notification_descriptor.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_fingerprint.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_id_generator.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_payload_codec.dart';

void main() {
  const idGen = NotificationIdGenerator();
  const fpGen = NotificationFingerprint();
  const codec = NotificationPayloadCodec();

  String buildValidEncodedPayload() {
    const date = LocalDate(2026, 12, 9);
    final token = idGen.generate(
      NotificationLogicalIdentity(
        category: NotificationCategory.habitReminder,
        sourceType: NotificationSourceType.habit,
        sourceId: 'habit-1',
        logicalOccurrenceDate: date,
      ),
    );
    final fp = fpGen.generate(
      NotificationFingerprintInput(
        category: NotificationCategory.habitReminder,
        sourceType: NotificationSourceType.habit,
        sourceId: 'habit-1',
        logicalOccurrenceDate: date,
        slotIndex: 0,
        intendedFireAtUtcMillis: 1796800000000,
        ianaTimezone: 'UTC',
        scheduleSignature: 'habit:540:0',
        disposition: NotificationDeliveryDisposition.scheduled,
      ),
    );
    return codec.encode(
      NotificationPayload(
        category: NotificationCategory.habitReminder,
        logicalKey: token.logicalKey,
        disposition: NotificationDeliveryDisposition.scheduled,
        fingerprint: fp,
      ),
    );
  }

  group('PendingNotificationDescriptor', () {
    test('maps valid app-managed payload into owned descriptor', () {
      final raw = buildValidEncodedPayload();
      final first = PendingNotificationDescriptor.fromRaw(
        notificationId: 42,
        payload: raw,
      );
      final second = PendingNotificationDescriptor.fromRaw(
        notificationId: 42,
        payload: raw,
      );

      expect(first, equals(second));
      expect(first.hashCode, equals(second.hashCode));
      expect(first.isOwned, isTrue);
      expect(first.ownership, PendingNotificationOwnership.owned);
      expect(
        first.payloadValidationStatus,
        NotificationPayloadParseStatus.valid,
      );
      expect(first.category, NotificationCategory.habitReminder);
      expect(first.disposition, NotificationDeliveryDisposition.scheduled);
      expect(first.logicalKey, startsWith('lk1:'));
      expect(first.fingerprint, startsWith('fp1:'));
    });

    test(
      'classifies unknown version, foreign owner, malformed, and unrelated safely',
      () {
        final map =
            jsonDecode(buildValidEncodedPayload()) as Map<String, dynamic>;

        final futureVersion = PendingNotificationDescriptor.fromRaw(
          notificationId: 10,
          payload: jsonEncode(Map<String, dynamic>.from(map)..['version'] = 2),
        );
        expect(futureVersion.isOwned, isFalse);
        expect(
          futureVersion.ownership,
          PendingNotificationOwnership.unsupportedVersion,
        );
        expect(futureVersion.logicalKey, isNull);
        expect(futureVersion.fingerprint, isNull);

        final foreign = PendingNotificationDescriptor.fromRaw(
          notificationId: 11,
          payload: jsonEncode(
            Map<String, dynamic>.from(map)..['owner'] = 'external_module',
          ),
        );
        expect(foreign.isOwned, isFalse);
        expect(foreign.ownership, PendingNotificationOwnership.foreignOwner);

        final malformed = PendingNotificationDescriptor.fromRaw(
          notificationId: 12,
          payload: '{corrupt-json',
        );
        expect(malformed.isOwned, isFalse);
        expect(
          malformed.ownership,
          PendingNotificationOwnership.malformedOrUnrelated,
        );
        expect(
          malformed.payloadValidationStatus,
          NotificationPayloadParseStatus.malformedJson,
        );

        final unrelated = PendingNotificationDescriptor.fromRaw(
          notificationId: 13,
          payload: null,
        );
        expect(unrelated.isOwned, isFalse);
        expect(
          unrelated.ownership,
          PendingNotificationOwnership.malformedOrUnrelated,
        );
        expect(
          unrelated.payloadValidationStatus,
          NotificationPayloadParseStatus.missingOrEmpty,
        );
      },
    );
  });
}
