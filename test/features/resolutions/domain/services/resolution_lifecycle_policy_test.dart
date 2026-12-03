import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/features/resolutions/domain/entities/resolution.dart';
import 'package:resolution_assistant/features/resolutions/domain/exceptions/domain_exceptions.dart';
import 'package:resolution_assistant/features/resolutions/domain/services/resolution_lifecycle_policy.dart';

void main() {
  group('ResolutionLifecyclePolicy', () {
    test('enforces all valid and invalid non-archive transitions', () {
      expect(
        ResolutionLifecyclePolicy.canTransition(
          from: ResolutionStatus.draft,
          to: ResolutionStatus.active,
        ),
        isTrue,
      );
      expect(
        ResolutionLifecyclePolicy.canTransition(
          from: ResolutionStatus.draft,
          to: ResolutionStatus.paused,
        ),
        isFalse,
      );
      expect(
        ResolutionLifecyclePolicy.canTransition(
          from: ResolutionStatus.active,
          to: ResolutionStatus.paused,
        ),
        isTrue,
      );
      expect(
        ResolutionLifecyclePolicy.canTransition(
          from: ResolutionStatus.paused,
          to: ResolutionStatus.completed,
        ),
        isTrue,
      );
      expect(
        ResolutionLifecyclePolicy.canTransition(
          from: ResolutionStatus.completed,
          to: ResolutionStatus.active,
        ),
        isFalse,
      );
      expect(
        ResolutionLifecyclePolicy.canTransition(
          from: ResolutionStatus.notAchieved,
          to: ResolutionStatus.active,
        ),
        isFalse,
      );
      expect(
        () => ResolutionLifecyclePolicy.assertTransitionAllowed(
          from: ResolutionStatus.completed,
          to: ResolutionStatus.notAchieved,
        ),
        throwsA(isA<InvalidLifecycleTransitionException>()),
      );
    });

    test('enforces preArchiveStatus rules when unarchiving', () {
      expect(
        ResolutionLifecyclePolicy.canTransition(
          from: ResolutionStatus.archived,
          to: ResolutionStatus.paused,
          preArchiveStatus: ResolutionStatus.active,
        ),
        isTrue,
      );
      expect(
        ResolutionLifecyclePolicy.canTransition(
          from: ResolutionStatus.archived,
          to: ResolutionStatus.active,
          preArchiveStatus: ResolutionStatus.active,
        ),
        isFalse,
      );
      expect(
        ResolutionLifecyclePolicy.canTransition(
          from: ResolutionStatus.archived,
          to: ResolutionStatus.completed,
          preArchiveStatus: ResolutionStatus.completed,
        ),
        isTrue,
      );
    });
  });
}
