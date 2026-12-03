import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';

void main() {
  group('LocalDate', () {
    test('parses and formats ISO YYYY-MM-DD dates accurately', () {
      final date = LocalDate.parse('2026-02-28');
      expect(date.year, 2026);
      expect(date.month, 2);
      expect(date.day, 28);
      expect(date.toIsoString(), '2026-02-28');
    });

    test('rejects invalid calendar dates like Feb 29 on non-leap year', () {
      expect(() => LocalDate.parse('2026-02-29'), throwsFormatException);
      expect(() => LocalDate.parse('2026-13-01'), throwsFormatException);
      expect(() => LocalDate.parse('2026/01/01'), throwsFormatException);
    });

    test(
      'computes addDays and inclusive spans across month/year boundaries',
      () {
        const start = LocalDate(2026, 1, 1);
        final ninetyDayEnd = start.addDays(89);
        expect(ninetyDayEnd, const LocalDate(2026, 3, 31));
        expect(start.daysInclusiveTo(ninetyDayEnd), 90);
        expect(ninetyDayEnd.differenceInDays(start), 89);
      },
    );

    test('compares dates chronologically', () {
      const a = LocalDate(2026, 12, 1);
      const b = LocalDate(2026, 12, 2);
      expect(a < b, isTrue);
      expect(b > a, isTrue);
      expect(a <= a, isTrue);
    });
  });
}
