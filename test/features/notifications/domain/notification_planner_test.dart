import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:resolution_assistant/core/utils/clock.dart';
import 'package:resolution_assistant/core/utils/local_date.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_category.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_plan_models.dart';
import 'package:resolution_assistant/features/notifications/domain/entities/notification_preferences.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_id_generator.dart';
import 'package:resolution_assistant/features/notifications/domain/services/notification_planner.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

final class _FixedClock implements AppClock {
  _FixedClock(this.utcNow, this.localDate, this.timezone);

  final DateTime utcNow;
  final LocalDate localDate;
  final String timezone;

  @override
  DateTime nowUtc() => utcNow;

  @override
  LocalDate todayLocal() => localDate;

  @override
  String currentTimezoneName() => timezone;
}

void main() {
  setUpAll(() {
    if (tz.timeZoneDatabase.locations.isEmpty) {
      tz_data.initializeTimeZones();
    }
  });

  const enabledPrefs = NotificationPreferences(
    notificationsEnabled: true,
    quietHoursEnabled: true,
    quietHoursStartMinutes: 22 * 60,
    quietHoursEndMinutes: 7 * 60,
  );

  NotificationPlanner plannerAt(
    DateTime utcNow, {
    String tzName = 'UTC',
    NotificationIdGenerator? idGen,
  }) {
    return NotificationPlanner(
      clock: _FixedClock(utcNow, LocalDate.fromDateTime(utcNow), tzName),
      idGenerator: idGen ?? const NotificationIdGenerator(),
    );
  }

  group('NotificationPlanner', () {
    test('returns empty plan when notifications are globally disabled', () {
      final result = plannerAt(DateTime.utc(2026, 12, 8, 8)).plan(
        candidates: const [
          HabitReminderPlanCandidate(
            habitId: 'habit-1',
            occurrenceDate: LocalDate(2026, 12, 8),
            preferredTimeMinutes: 10 * 60,
            ianaTimezone: 'UTC',
            isHabitActive: true,
            remindersEnabled: true,
          ),
        ],
        preferences: NotificationPreferences.defaults(),
      );

      expect(result.isSuccess, isTrue);
      expect(result.desiredNotifications, isEmpty);
      expect(
        result.diagnostics.single.code,
        NotificationPlanDiagnosticCode.globallyDisabled,
      );
    });

    test(
      'plans all four approved categories deterministically and chronologically',
      () {
        final planner = plannerAt(
          DateTime.utc(2026, 12, 8, 6),
          tzName: 'Asia/Kolkata',
        );
        final candidates = [
          const ResolutionDeadlinePlanCandidate(
            resolutionId: 'res-1',
            targetEndDate: LocalDate(2026, 12, 12),
            deadlineReminderDaysBefore: 2,
            ianaTimezone: 'Asia/Kolkata',
            isResolutionActive: true,
          ),
          PauseResumeNudgePlanCandidate(
            resolutionId: 'res-paused',
            pauseRecordId: 'pause-1',
            resumeNudgeAtUtcMillis: DateTime.utc(
              2026,
              12,
              9,
              10,
            ).millisecondsSinceEpoch,
            ianaTimezone: 'Asia/Kolkata',
            isResolutionPaused: true,
            isPauseOpen: true,
          ),
          const HabitReminderPlanCandidate(
            habitId: 'habit-1',
            occurrenceDate: LocalDate(2026, 12, 8),
            preferredTimeMinutes: 18 * 60,
            ianaTimezone: 'Asia/Kolkata',
            isHabitActive: true,
            remindersEnabled: true,
          ),
          const ResolutionReminderPlanCandidate(
            resolutionId: 'res-1',
            scheduleId: 'sched-1',
            occurrenceDate: LocalDate(2026, 12, 8),
            preferredTimeMinutes: 14 * 60,
            ianaTimezone: 'Asia/Kolkata',
            isResolutionActive: true,
            remindersEnabled: true,
          ),
        ];

        final first = planner.plan(
          candidates: candidates,
          preferences: enabledPrefs,
        );
        final second = planner.plan(
          candidates: candidates,
          preferences: enabledPrefs,
        );

        expect(first.isSuccess, isTrue);
        expect(first.desiredNotifications, equals(second.desiredNotifications));
        expect(first.desiredNotifications.map((n) => n.category).toList(), [
          NotificationCategory.resolutionReminder,
          NotificationCategory.habitReminder,
          NotificationCategory.pauseResumeNudge,
          NotificationCategory.resolutionDeadline,
        ]);
        for (final item in first.desiredNotifications) {
          expect(item.encodedPayload.contains('res-1'), isFalse);
          expect(item.encodedPayload.contains('habit-1'), isFalse);
          expect(item.encodedPayload.contains('res-paused'), isFalse);
        }
      },
    );

    test(
      'filters disabled, inactive, suppressed, invalid, and past candidates safely',
      () {
        final result = plannerAt(DateTime.utc(2026, 12, 8, 12)).plan(
          candidates: const [
            ResolutionReminderPlanCandidate(
              resolutionId: 'res-inactive',
              scheduleId: 's1',
              occurrenceDate: LocalDate(2026, 12, 8),
              preferredTimeMinutes: 15 * 60,
              ianaTimezone: 'UTC',
              isResolutionActive: false,
              remindersEnabled: true,
            ),
            HabitReminderPlanCandidate(
              habitId: 'habit-disabled',
              occurrenceDate: LocalDate(2026, 12, 8),
              preferredTimeMinutes: 15 * 60,
              ianaTimezone: 'UTC',
              isHabitActive: true,
              remindersEnabled: false,
            ),
            HabitReminderPlanCandidate(
              habitId: 'habit-done',
              occurrenceDate: LocalDate(2026, 12, 8),
              preferredTimeMinutes: 15 * 60,
              ianaTimezone: 'UTC',
              isHabitActive: true,
              remindersEnabled: true,
              isTaskSuppressed: true,
            ),
            ResolutionReminderPlanCandidate(
              resolutionId: 'res-bad-time',
              scheduleId: 's2',
              occurrenceDate: LocalDate(2026, 12, 8),
              preferredTimeMinutes: 1440,
              ianaTimezone: 'UTC',
              isResolutionActive: true,
              remindersEnabled: true,
            ),
            ResolutionReminderPlanCandidate(
              resolutionId: 'res-bad-tz',
              scheduleId: 's3',
              occurrenceDate: LocalDate(2026, 12, 8),
              preferredTimeMinutes: 15 * 60,
              ianaTimezone: 'Mars/Olympus',
              isResolutionActive: true,
              remindersEnabled: true,
            ),
            ResolutionReminderPlanCandidate(
              resolutionId: 'res-exact-now',
              scheduleId: 's4',
              occurrenceDate: LocalDate(2026, 12, 8),
              preferredTimeMinutes: 12 * 60,
              ianaTimezone: 'UTC',
              isResolutionActive: true,
              remindersEnabled: true,
            ),
            HabitReminderPlanCandidate(
              habitId: 'habit-valid',
              occurrenceDate: LocalDate(2026, 12, 8),
              preferredTimeMinutes: 15 * 60,
              ianaTimezone: 'UTC',
              isHabitActive: true,
              remindersEnabled: true,
            ),
          ],
          preferences: enabledPrefs,
        );

        expect(result.isSuccess, isTrue);
        expect(result.desiredNotifications.single.sourceId, 'habit-valid');
        expect(result.diagnostics.map((d) => d.code).toSet(), {
          NotificationPlanDiagnosticCode.sourceInactive,
          NotificationPlanDiagnosticCode.remindersDisabled,
          NotificationPlanDiagnosticCode.taskSuppressed,
          NotificationPlanDiagnosticCode.invalidSchedule,
          NotificationPlanDiagnosticCode.invalidTimezone,
          NotificationPlanDiagnosticCode.pastOccurrence,
        });
      },
    );

    test(
      'emits expiredDeferredOccurrence when deferred target is already past',
      () {
        final result = plannerAt(DateTime.utc(2026, 12, 8, 9)).plan(
          candidates: const [
            HabitReminderPlanCandidate(
              habitId: 'habit-stale-deferred',
              occurrenceDate: LocalDate(2026, 12, 8),
              preferredTimeMinutes: 2 * 60,
              ianaTimezone: 'UTC',
              isHabitActive: true,
              remindersEnabled: true,
            ),
          ],
          preferences: enabledPrefs,
        );

        expect(result.desiredNotifications, isEmpty);
        expect(
          result.diagnostics.single.code,
          NotificationPlanDiagnosticCode.expiredDeferredOccurrence,
        );
        expect(
          result.diagnostics.single.detailCode,
          'expired_deferred_occurrence',
        );
      },
    );

    test(
      'deduplicates duplicates and preserves logical ID across TZ changes',
      () {
        final planner = plannerAt(
          DateTime.utc(2026, 12, 8, 0),
          tzName: 'America/New_York',
        );
        const ny = ResolutionReminderPlanCandidate(
          resolutionId: 'res-tz',
          scheduleId: 'sched-1',
          occurrenceDate: LocalDate(2026, 12, 8),
          preferredTimeMinutes: 23 * 60,
          ianaTimezone: 'America/New_York',
          isResolutionActive: true,
          remindersEnabled: true,
        );

        final nyPlan = planner.plan(
          candidates: const [ny, ny],
          preferences: enabledPrefs,
        );
        expect(nyPlan.desiredNotifications, hasLength(1));
        expect(
          nyPlan.diagnostics.map((d) => d.code),
          contains(NotificationPlanDiagnosticCode.duplicateLogicalNotification),
        );

        final londonPlan = planner.plan(
          candidates: const [
            ResolutionReminderPlanCandidate(
              resolutionId: 'res-tz',
              scheduleId: 'sched-1',
              occurrenceDate: LocalDate(2026, 12, 8),
              preferredTimeMinutes: 23 * 60,
              ianaTimezone: 'Europe/London',
              isResolutionActive: true,
              remindersEnabled: true,
            ),
          ],
          preferences: enabledPrefs,
        );

        final nyItem = nyPlan.desiredNotifications.single;
        final londonItem = londonPlan.desiredNotifications.single;
        expect(nyItem.notificationId, londonItem.notificationId);
        expect(nyItem.logicalKey, londonItem.logicalKey);
        expect(
          nyItem.disposition,
          NotificationDeliveryDisposition.deferredOnce,
        );
        expect(
          londonItem.disposition,
          NotificationDeliveryDisposition.deferredOnce,
        );
        expect(
          nyItem.intendedFireAtUtcMillis,
          isNot(londonItem.intendedFireAtUtcMillis),
        );
        expect(nyItem.fingerprint, isNot(londonItem.fingerprint));
      },
    );

    test('detects distinct-identity ID collision and fails safely', () {
      final collidingIdGen = NotificationIdGenerator(
        digestBuilder: (bytes) {
          final out = Uint8List(32);
          out[3] = 0x09;
          out[2] = 0x03;
          out[15] = bytes.fold<int>(0, (acc, b) => (acc + b) & 0xff);
          return out;
        },
      );

      final result =
          plannerAt(DateTime.utc(2026, 12, 8, 0), idGen: collidingIdGen).plan(
            candidates: const [
              HabitReminderPlanCandidate(
                habitId: 'habit-a',
                occurrenceDate: LocalDate(2026, 12, 8),
                preferredTimeMinutes: 10 * 60,
                ianaTimezone: 'UTC',
                isHabitActive: true,
                remindersEnabled: true,
              ),
              HabitReminderPlanCandidate(
                habitId: 'habit-b',
                occurrenceDate: LocalDate(2026, 12, 8),
                preferredTimeMinutes: 11 * 60,
                ianaTimezone: 'UTC',
                isHabitActive: true,
                remindersEnabled: true,
              ),
            ],
            preferences: enabledPrefs,
          );

      expect(result.isSuccess, isFalse);
      expect(result.hasCollisionError, isTrue);
      expect(result.desiredNotifications, isEmpty);
      expect(
        result.diagnostics.map((d) => d.code),
        contains(NotificationPlanDiagnosticCode.idCollision),
      );
    });
  });
}
