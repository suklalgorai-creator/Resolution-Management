import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_category.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_fingerprint.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_id_generator.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_payload_codec.dart';

void main() {
  group('NotificationPayloadCodec', () {
    const codec = NotificationPayloadCodec();
    const idGen = NotificationIdGenerator();
    const fpGen = NotificationFingerprint();

    NotificationPayload buildPayload() {
      const date = LocalDate(2026, 12, 8);
      final token = idGen.generate(
        NotificationLogicalIdentity(
          category: NotificationCategory.resolutionReminder,
          sourceType: NotificationSourceType.resolution,
          sourceId: 'res-secret-id',
          logicalOccurrenceDate: date,
        ),
      );
      final fp = fpGen.generate(
        NotificationFingerprintInput(
          category: NotificationCategory.resolutionReminder,
          sourceType: NotificationSourceType.resolution,
          sourceId: 'res-secret-id',
          logicalOccurrenceDate: date,
          slotIndex: 0,
          intendedFireAtUtcMillis: 1796700000000,
          ianaTimezone: 'Asia/Kolkata',
          scheduleSignature: 'sched-1:540:0',
          disposition: NotificationDeliveryDisposition.deferredOnce,
        ),
      );
      return NotificationPayload(
        category: NotificationCategory.resolutionReminder,
        logicalKey: token.logicalKey,
        disposition: NotificationDeliveryDisposition.deferredOnce,
        fingerprint: fp,
      );
    }

    test('roundtrips v1 payload without leaking sensitive content', () {
      final payload = buildPayload();
      final encoded = codec.encode(payload);

      expect(
        utf8.encode(encoded).length,
        lessThanOrEqualTo(NotificationPayload.maxEncodedLengthBytes),
      );
      expect(encoded.contains('res-secret-id'), isFalse);
      expect(encoded.contains('title'), isFalse);
      expect(encoded.contains('body'), isFalse);

      final parsed = codec.tryDecode(encoded);
      expect(parsed.isValid, isTrue);
      expect(parsed.isOwned, isTrue);
      expect(parsed.payload, equals(payload));
    });

    test('handles unknown payload versions safely without throwing', () {
      final base =
          jsonDecode(codec.encode(buildPayload())) as Map<String, dynamic>;
      for (final version in <int>[0, 2, 99]) {
        base['version'] = version;
        final result = codec.tryDecode(jsonEncode(base));
        expect(result.isValid, isFalse);
        expect(result.isOwned, isFalse);
        expect(
          result.status,
          NotificationPayloadParseStatus.unsupportedVersion,
        );
        expect(result.rawVersion, version);
      }
    });

    test(
      'rejects foreign owner, extra fields, and malformed inputs safely',
      () {
        final validMap =
            jsonDecode(codec.encode(buildPayload())) as Map<String, dynamic>;

        final foreign = Map<String, dynamic>.from(validMap)
          ..['owner'] = 'other_feature';
        expect(
          codec.tryDecode(jsonEncode(foreign)).status,
          NotificationPayloadParseStatus.foreignOwner,
        );

        final withTitle = Map<String, dynamic>.from(validMap)
          ..['title'] = 'Personal Goal';
        expect(
          codec.tryDecode(jsonEncode(withTitle)).status,
          NotificationPayloadParseStatus.invalidSchema,
        );

        final badKind = Map<String, dynamic>.from(validMap)
          ..['kind'] = 'daily_summary';
        expect(
          codec.tryDecode(jsonEncode(badKind)).status,
          NotificationPayloadParseStatus.invalidSchema,
        );

        expect(
          codec.tryDecode(null).status,
          NotificationPayloadParseStatus.missingOrEmpty,
        );
        expect(
          codec.tryDecode('   ').status,
          NotificationPayloadParseStatus.missingOrEmpty,
        );
        expect(
          codec.tryDecode('{not-json').status,
          NotificationPayloadParseStatus.malformedJson,
        );
        expect(
          codec.tryDecode('["array"]').status,
          NotificationPayloadParseStatus.malformedJson,
        );
        expect(
          codec.tryDecode('{"version":1}\n').status,
          NotificationPayloadParseStatus.containsControlCharacters,
        );
        expect(
          codec.tryDecode('x' * 300).status,
          NotificationPayloadParseStatus.oversized,
        );
      },
    );
  });
}
