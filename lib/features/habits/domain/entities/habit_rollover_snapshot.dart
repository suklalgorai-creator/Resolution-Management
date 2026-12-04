import '../../../../core/utils/local_date.dart';
import 'habit.dart';
import 'habit_pause_record.dart';

/// Read-only Habit lifecycle & pause snapshot consumed during overdue task
/// rollover classification (`P2-2`, Schema `v4`).
///
/// Missing Habit rows are omitted from batch snapshot maps rather than
/// synthesized here so rollover callers can distinguish absent test fixtures
/// from persisted soft-deleted rows (`isDeleted == true`).
final class HabitRolloverSnapshot {
  const HabitRolloverSnapshot({
    required this.habitId,
    required this.status,
    required this.isDeleted,
    this.archivedAtUtcMillis,
    this.archivedLocalDate,
    this.pauseHistory = const [],
  });

  final String habitId;
  final HabitStatus status;
  final bool isDeleted;
  final int? archivedAtUtcMillis;
  final LocalDate? archivedLocalDate;
  final List<HabitPauseRecord> pauseHistory;
}
