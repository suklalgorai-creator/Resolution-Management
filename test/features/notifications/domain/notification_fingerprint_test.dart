import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_category.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_fingerprint.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

void main() {
  group('NotificationFingerprint', () {
    const generator = NotificationFingerprint();

    NotificationFingerprintInput buildInput({
      NotificationCategory category = NotificationCategory.resolutionReminder,
      NotificationSourceType sourceType = NotificationSourceType.resolution,
      String sourceId = 'res-1',
      LocalDate date = const LocalDate(2026, 12, 8),
      int slotIndex = 0,
      int fireAtUtcMillis = 1796700000000,
      String timezone = 'America/New_York',
      String scheduleSignature = 'sched-1:540:0',
      NotificationDeliveryDisposition disposition =
          NotificationDeliveryDisposition.scheduled,
    }) {
      return NotificationFingerprintInput(
        category: category,
        sourceType: sourceType,
        sourceId: sourceId,
        logicalOccurrenceDate: date,
        slotIndex: slotIndex,
        intendedFireAtUtcMillis: fireAtUtcMillis,
        ianaTimezone: timezone,
        scheduleSignature: scheduleSignature,
        disposition: disposition,
      );
    }

    test(
      'produces deterministic versioned fingerprint free of sensitive text',
      () {
        final fp1 = generator.generate(buildInput());
        final fp2 = generator.generate(buildInput());

        expect(fp1, fp2);
        expect(NotificationFingerprint.isValid(fp1), isTrue);
        expect(fp1, startsWith('fp1:'));
        expect(fp1.contains('res-1'), isFalse);
        expect(fp1.contains('America'), isFalse);
      },
    );

    test(
      'changes when timestamp, timezone, category, source, or config changes',
      () {
        final baseline = generator.generate(buildInput());

        expect(
          generator.generate(buildInput(fireAtUtcMillis: 1796700060000)),
          isNot(baseline),
        );
        expect(
          generator.generate(buildInput(timezone: 'Europe/London')),
          isNot(baseline),
        );
        expect(
          generator.generate(
            buildInput(category: NotificationCategory.resolutionDeadline),
          ),
          isNot(baseline),
        );
        expect(
          generator.generate(
            buildInput(
              category: NotificationCategory.habitReminder,
              sourceType: NotificationSourceType.habit,
            ),
          ),
          isNot(baseline),
        );
        expect(
          generator.generate(buildInput(sourceId: 'res-2')),
          isNot(baseline),
        );
        expect(
          generator.generate(buildInput(scheduleSignature: 'sched-1:600:0')),
          isNot(baseline),
        );
        expect(
          generator.generate(
            buildInput(
              disposition: NotificationDeliveryDisposition.deferredOnce,
            ),
          ),
          isNot(baseline),
        );
      },
    );

    test('rejects invalid input metadata', () {
      expect(
        () => buildInput(fireAtUtcMillis: 0),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => buildInput(timezone: 'PST'),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => buildInput(scheduleSignature: 'bad\nsig'),
        throwsA(isA<DomainValidationException>()),
      );
    });
  });
}
