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

    test('rejects invalid calendar dates and non-YYYY-MM-DD strings', () {
      expect(() => LocalDate.parse('2026-02-29'), throwsFormatException);
      expect(() => LocalDate.parse('2100-02-29'), throwsFormatException);
      expect(() => LocalDate.parse('2026-02-30'), throwsFormatException);
      expect(() => LocalDate.parse('2026-04-31'), throwsFormatException);
      expect(() => LocalDate.parse('2026-13-01'), throwsFormatException);
      expect(() => LocalDate.parse('2026-00-10'), throwsFormatException);
      expect(() => LocalDate.parse('2026/01/01'), throwsFormatException);
      expect(() => LocalDate.parse('2026-6-1'), throwsFormatException);
      expect(() => LocalDate.parse('+2026-06-01'), throwsFormatException);
      expect(() => LocalDate.parse(' 2026-06-01'), throwsFormatException);
      expect(() => LocalDate.parse('abcd-ef-gh'), throwsFormatException);
      expect(LocalDate.parse('2024-02-29'), const LocalDate(2024, 2, 29));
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
