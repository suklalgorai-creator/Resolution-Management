import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_category.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_digest.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_id_generator.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

void main() {
  group('NotificationDigest & NotificationIdGenerator', () {
    test('matches standard SHA-256 NIST reference vectors', () {
      expect(
        NotificationDigest.sha256Hex(utf8.encode('')),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
      expect(
        NotificationDigest.sha256Hex(utf8.encode('abc')),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });

    test(
      'produces identical IDs and logical keys across generator instances',
      () {
        const firstGen = NotificationIdGenerator();
        const secondGen = NotificationIdGenerator();
        final identity = NotificationLogicalIdentity(
          category: NotificationCategory.resolutionReminder,
          sourceType: NotificationSourceType.resolution,
          sourceId: 'res-abc-123',
          logicalOccurrenceDate: const LocalDate(2026, 12, 8),
          slotIndex: 0,
        );

        final first = firstGen.generate(identity);
        final second = secondGen.generate(identity);

        expect(first.notificationId, second.notificationId);
        expect(first.logicalKey, second.logicalKey);
        expect(
          NotificationIdGenerator.isValidPlatformId(first.notificationId),
          isTrue,
        );
        expect(
          NotificationIdGenerator.isValidLogicalKey(first.logicalKey),
          isTrue,
        );
      },
    );

    test(
      'separates categories, source types, source IDs, dates, and slots',
      () {
        const generator = NotificationIdGenerator();
        const date = LocalDate(2026, 12, 8);

        final tokens = [
          generator.generate(
            NotificationLogicalIdentity(
              category: NotificationCategory.resolutionReminder,
              sourceType: NotificationSourceType.resolution,
              sourceId: 'id-1',
              logicalOccurrenceDate: date,
            ),
          ),
          generator.generate(
            NotificationLogicalIdentity(
              category: NotificationCategory.resolutionDeadline,
              sourceType: NotificationSourceType.resolution,
              sourceId: 'id-1',
              logicalOccurrenceDate: date,
            ),
          ),
          generator.generate(
            NotificationLogicalIdentity(
              category: NotificationCategory.pauseResumeNudge,
              sourceType: NotificationSourceType.resolution,
              sourceId: 'id-1',
              logicalOccurrenceDate: date,
            ),
          ),
          generator.generate(
            NotificationLogicalIdentity(
              category: NotificationCategory.habitReminder,
              sourceType: NotificationSourceType.habit,
              sourceId: 'id-1',
              logicalOccurrenceDate: date,
            ),
          ),
          generator.generate(
            NotificationLogicalIdentity(
              category: NotificationCategory.resolutionReminder,
              sourceType: NotificationSourceType.resolution,
              sourceId: 'id-2',
              logicalOccurrenceDate: date,
            ),
          ),
          generator.generate(
            NotificationLogicalIdentity(
              category: NotificationCategory.resolutionReminder,
              sourceType: NotificationSourceType.resolution,
              sourceId: 'id-1',
              logicalOccurrenceDate: date.addDays(1),
            ),
          ),
          generator.generate(
            NotificationLogicalIdentity(
              category: NotificationCategory.resolutionReminder,
              sourceType: NotificationSourceType.resolution,
              sourceId: 'id-1',
              logicalOccurrenceDate: date,
              slotIndex: 1,
            ),
          ),
        ];

        expect(
          tokens.map((t) => t.notificationId).toSet(),
          hasLength(tokens.length),
        );
        expect(
          tokens.map((t) => t.logicalKey).toSet(),
          hasLength(tokens.length),
        );
      },
    );

    test('prevents delimiter ambiguity across sourceId and logicalVariant', () {
      const generator = NotificationIdGenerator();
      const date = LocalDate(2026, 12, 8);

      final first = generator.generate(
        NotificationLogicalIdentity(
          category: NotificationCategory.resolutionDeadline,
          sourceType: NotificationSourceType.resolution,
          sourceId: 'res|a',
          logicalOccurrenceDate: date,
          logicalVariant: 'b',
        ),
      );
      final second = generator.generate(
        NotificationLogicalIdentity(
          category: NotificationCategory.resolutionDeadline,
          sourceType: NotificationSourceType.resolution,
          sourceId: 'res',
          logicalOccurrenceDate: date,
          logicalVariant: 'a|b',
        ),
      );

      expect(first.logicalKey, isNot(equals(second.logicalKey)));
      expect(first.notificationId, isNot(equals(second.notificationId)));
    });

    test('never returns 0 and stays within positive 31-bit integer range', () {
      final zeroFirstWordGen = NotificationIdGenerator(
        digestBuilder: (_) => Uint8List.fromList(<int>[
          0x00, 0x00, 0x00, 0x00,
          0x80, 0x00, 0x00, 0x00, // sign bit only -> 0 after & 0x7fffffff
          0x00, 0x00, 0x00, 0x2a, // fallback to 42
          0x00, 0x00, 0x00, 0x01,
        ]),
      );

      final token = zeroFirstWordGen.generate(
        NotificationLogicalIdentity(
          category: NotificationCategory.habitReminder,
          sourceType: NotificationSourceType.habit,
          sourceId: 'habit-1',
          logicalOccurrenceDate: const LocalDate(2026, 12, 8),
        ),
      );
      expect(token.notificationId, 42);
      expect(
        NotificationIdGenerator.isValidPlatformId(token.notificationId),
        isTrue,
      );

      final allZeroGen = NotificationIdGenerator(
        digestBuilder: (_) => Uint8List(32),
      );
      final fallbackToken = allZeroGen.generate(
        NotificationLogicalIdentity(
          category: NotificationCategory.habitReminder,
          sourceType: NotificationSourceType.habit,
          sourceId: 'habit-1',
          logicalOccurrenceDate: const LocalDate(2026, 12, 8),
        ),
      );
      expect(fallbackToken.notificationId, 1);
    });

    test(
      'produces collision-free IDs across a large sample and validates bounds',
      () {
        const generator = NotificationIdGenerator();
        final ids = <int>{};
        const startDate = LocalDate(2026, 12, 1);

        for (var sourceIndex = 0; sourceIndex < 250; sourceIndex++) {
          for (var day = 0; day < 14; day++) {
            final token = generator.generate(
              NotificationLogicalIdentity(
                category: sourceIndex.isEven
                    ? NotificationCategory.resolutionReminder
                    : NotificationCategory.habitReminder,
                sourceType: sourceIndex.isEven
                    ? NotificationSourceType.resolution
                    : NotificationSourceType.habit,
                sourceId: 'source-$sourceIndex',
                logicalOccurrenceDate: startDate.addDays(day),
              ),
            );
            expect(
              token.notificationId,
              inInclusiveRange(
                NotificationIdGenerator.minPlatformId,
                NotificationIdGenerator.maxPlatformId,
              ),
            );
            expect(ids.add(token.notificationId), isTrue);
          }
        }
        expect(ids, hasLength(3500));

        expect(
          () => NotificationLogicalIdentity(
            category: NotificationCategory.resolutionReminder,
            sourceType: NotificationSourceType.resolution,
            sourceId: '',
            logicalOccurrenceDate: startDate,
          ),
          throwsA(isA<DomainValidationException>()),
        );
      },
    );
  });
}
