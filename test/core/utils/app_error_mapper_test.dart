import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/app/router/app_router.dart';
import 'package:resolution_assistant/core/utils/app_error_mapper.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';

void main() {
  group('AppErrorMapper', () {
    test('returns domain validation messages directly', () {
      const err = DomainValidationException('Title is required.');
      expect(AppErrorMapper.toUserMessage(err), 'Title is required.');
    });

    test(
      'masks unexpected internal exceptions to prevent data/SQL leakage',
      () {
        final raw = StateError(
          'SqliteException: secret personal motivation text',
        );
        final msg = AppErrorMapper.toUserMessage(raw);
        expect(msg, 'Something went wrong. Please try again.');
        expect(msg.contains('SqliteException'), isFalse);
        expect(msg.contains('secret'), isFalse);
      },
    );
  });

  group('AppRoutes deep-link validation', () {
    test('accepts valid UUID/slug IDs and rejects malformed input', () {
      expect(AppRoutes.isValidResolutionId('res-123_abc'), isTrue);
      expect(
        AppRoutes.isValidResolutionId('01938a4f-7b2c-7000-8000-000000000001'),
        isTrue,
      );
      expect(AppRoutes.isValidResolutionId(''), isFalse);
      expect(AppRoutes.isValidResolutionId('../etc/passwd'), isFalse);
      expect(AppRoutes.isValidResolutionId('id with spaces'), isFalse);
    });
  });
}
