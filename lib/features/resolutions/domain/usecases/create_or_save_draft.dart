import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../entities/resolution.dart';
import '../entities/resolution_audit_event.dart';
import '../entities/resolution_milestone.dart';
import '../entities/resolution_schedule.dart';
import '../entities/target_progress_entry.dart';
import '../ports/daily_schedule_sync_port.dart';
import '../ports/resolution_reminder_port.dart';
import '../repositories/resolution_repository.dart';
import 'resolution_usecase_helpers.dart';

final class ScheduleInput {
  const ScheduleInput({
    required this.recurrenceType,
    required this.selectedDaysMask,
    this.intervalDays,
    this.intervalAnchorDate,
    this.weeklyTargetCount,
    this.preferredTimeMinutes,
    this.expectedDurationMinutes,
    this.dailyQuantity,
    this.remindersEnabled = false,
    this.reminderDaysMask,
    this.reminderOffsetMinutes = 0,
  });

  final RecurrenceType recurrenceType;
  final int selectedDaysMask;
  final int? intervalDays;
  final LocalDate? intervalAnchorDate;
  final int? weeklyTargetCount;
  final int? preferredTimeMinutes;
  final int? expectedDurationMinutes;
  final double? dailyQuantity;
  final bool remindersEnabled;
  final int? reminderDaysMask;
  final int reminderOffsetMinutes;
}

final class MilestoneInput {
  const MilestoneInput({required this.title, this.description});

  final String title;
  final String? description;
}

final class CreateResolutionCommand {
  const CreateResolutionCommand({
    required this.id,
    this.ownerId,
    required this.title,
    this.description,
    this.motivation,
    this.category,
    this.priority = ResolutionPriority.medium,
    this.iconKey,
    this.accentKey,
    this.startDate,
    this.endDate,
    this.presetDurationDays,
    this.targetValue,
    this.targetUnit,
    this.initialAchievedValue = 0.0,
    this.deadlineReminderDaysBefore,
    this.schedule,
    this.milestones = const [],
    this.activateImmediately = false,
  });

  final String id;
  final String? ownerId;
  final String title;
  final String? description;
  final String? motivation;
  final ResolutionCategory? category;
  final ResolutionPriority priority;
  final String? iconKey;
  final ResolutionAccent? accentKey;
  final LocalDate? startDate;
  final LocalDate? endDate;

  /// If provided and [endDate] is null, sets `endDate = startDate + (N - 1)`.
  final int? presetDurationDays;
  final double? targetValue;
  final String? targetUnit;
  final double initialAchievedValue;
  final int? deadlineReminderDaysBefore;
  final ScheduleInput? schedule;
  final List<MilestoneInput> milestones;
  final bool activateImmediately;
}

/// Creates a new `Draft` or immediately `Active` resolution (`BR-01`, `BR-02`, `BR-15`).
final class CreateOrSaveDraft {
  const CreateOrSaveDraft({
    required ResolutionRepository repository,
    required DailyScheduleSyncPort scheduleSyncPort,
    required ResolutionReminderPort reminderPort,
    required AppClock clock,
    required String Function() idGenerator,
  }) : _repository = repository,
       _scheduleSyncPort = scheduleSyncPort,
       _reminderPort = reminderPort,
       _clock = clock,
       _idGenerator = idGenerator;

  final ResolutionRepository _repository;
  final DailyScheduleSyncPort _scheduleSyncPort;
  final ResolutionReminderPort _reminderPort;
  final AppClock _clock;
  final String Function() _idGenerator;

  Future<Resolution> call(CreateResolutionCommand command) async {
    final trimmedTitle = ResolutionUseCaseHelpers.validateTitle(command.title);
    final nowMillis = _clock.nowUtc().millisecondsSinceEpoch;
    final today = _clock.todayLocal();
    final timezone = _clock.currentTimezoneName();

    final effectiveStartDate =
        command.startDate ?? (command.activateImmediately ? today : null);

    LocalDate? effectiveEndDate = command.endDate;
    if (effectiveEndDate == null &&
        command.presetDurationDays != null &&
        effectiveStartDate != null) {
      effectiveEndDate = effectiveStartDate.addDays(
        command.presetDurationDays! - 1,
      );
    }

    ResolutionUseCaseHelpers.validateDates(
      startDate: effectiveStartDate,
      endDate: effectiveEndDate,
    );
    ResolutionUseCaseHelpers.validateTarget(
      targetValue: command.targetValue,
      targetUnit: command.targetUnit,
    );

    final status = command.activateImmediately
        ? ResolutionStatus.active
        : ResolutionStatus.draft;

    final resolution = Resolution(
      id: command.id,
      ownerId: command.ownerId,
      title: trimmedTitle,
      description: command.description?.trim(),
      motivation: command.motivation?.trim(),
      category: command.category,
      priority: command.priority,
      status: status,
      iconKey: command.iconKey,
      accentKey: command.accentKey,
      startDate: effectiveStartDate,
      endDate: effectiveEndDate,
      firstActivatedLocalDate: command.activateImmediately ? today : null,
      timezone: timezone,
      targetValue: command.targetValue,
      targetUnit: command.targetUnit?.trim(),
      achievedValue: command.initialAchievedValue < 0
          ? 0.0
          : command.initialAchievedValue,
      deadlineReminderDaysBefore: command.deadlineReminderDaysBefore,
      createdAtUtcMillis: nowMillis,
      updatedAtUtcMillis: nowMillis,
    );

    if (command.activateImmediately) {
      ResolutionUseCaseHelpers.validateReadyForActivation(resolution);
    }

    ResolutionSchedule? initialSchedule;
    if (command.schedule != null) {
      final s = command.schedule!;
      final effectiveFrom = effectiveStartDate ?? today;
      initialSchedule = ResolutionSchedule(
        id: _idGenerator(),
        resolutionId: resolution.id,
        recurrenceType: s.recurrenceType,
        selectedDaysMask: s.selectedDaysMask,
        intervalDays: s.intervalDays,
        intervalAnchorDate:
            s.intervalAnchorDate ??
            (s.recurrenceType == RecurrenceType.customInterval
                ? effectiveFrom
                : null),
        weeklyTargetCount: s.weeklyTargetCount,
        preferredTimeMinutes: s.preferredTimeMinutes,
        expectedDurationMinutes: s.expectedDurationMinutes,
        dailyQuantity: s.dailyQuantity,
        remindersEnabled: s.remindersEnabled,
        reminderDaysMask: s.reminderDaysMask,
        reminderOffsetMinutes: s.reminderOffsetMinutes,
        effectiveFrom: effectiveFrom,
        createdAtUtcMillis: nowMillis,
      );
      ResolutionUseCaseHelpers.validateSchedule(initialSchedule);
    }

    final milestones = <ResolutionMilestone>[];
    for (var i = 0; i < command.milestones.length; i++) {
      final m = command.milestones[i];
      final title = m.title.trim();
      if (title.isEmpty) continue;
      milestones.add(
        ResolutionMilestone(
          id: _idGenerator(),
          resolutionId: resolution.id,
          title: title,
          description: m.description?.trim(),
          sequence: i,
          createdAtUtcMillis: nowMillis,
        ),
      );
    }

    final auditEvent = ResolutionAuditEvent(
      id: _idGenerator(),
      resolutionId: resolution.id,
      eventType: AuditEventType.created,
      toStatus: status,
      occurredAtUtcMillis: nowMillis,
    );

    final initialTargetProgress = resolution.achievedValue > 0
        ? TargetProgressEntry(
            id: _idGenerator(),
            resolutionId: resolution.id,
            deltaValue: resolution.achievedValue,
            sourceType: ProgressSourceType.manual,
            loggedLocalDate: effectiveStartDate ?? today,
            note: 'Initial achieved progress',
            createdAtUtcMillis: nowMillis,
          )
        : null;

    await _repository.saveResolution(
      resolution: resolution,
      initialSchedule: initialSchedule,
      milestones: milestones,
      initialTargetProgress: initialTargetProgress,
      auditEvent: auditEvent,
    );

    if (resolution.status == ResolutionStatus.active) {
      await ResolutionUseCaseHelpers.syncActiveTasksAndReminders(
        resolution: resolution,
        schedule: initialSchedule,
        today: today,
        scheduleSyncPort: _scheduleSyncPort,
        reminderPort: _reminderPort,
      );
    }

    return resolution;
  }
}
