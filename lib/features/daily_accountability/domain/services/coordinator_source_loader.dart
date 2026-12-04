import '../../../habits/domain/entities/habit.dart';
import '../../../habits/domain/entities/habit_pause_record.dart';
import '../../../habits/domain/repositories/habit_repository.dart';
import '../../../resolutions/domain/entities/resolution.dart';
import '../../../resolutions/domain/entities/resolution_pause_record.dart';
import '../../../resolutions/domain/entities/resolution_schedule.dart';
import '../../../resolutions/domain/repositories/resolution_repository.dart';

typedef ResolutionSourceData = ({
  Resolution resolution,
  List<ResolutionSchedule> schedules,
  List<ResolutionPauseRecord> pauseHistory,
});

typedef HabitSyncInputs = ({
  List<Habit> activeHabits,
  List<Habit> inactiveHabits,
  Map<String, List<HabitPauseRecord>> pausesByHabit,
});

/// Loads active Resolution and Habit inputs for [TaskGenerationCoordinator]
/// (`[F-7]` minimal extraction keeping coordinator size bounded).
final class CoordinatorSourceLoader {
  const CoordinatorSourceLoader({
    required ResolutionRepository resolutionRepository,
    required HabitRepository habitRepository,
  }) : _resolutionRepository = resolutionRepository,
       _habitRepository = habitRepository;

  final ResolutionRepository _resolutionRepository;
  final HabitRepository _habitRepository;

  Future<List<ResolutionSourceData>> loadActiveResolutionSources() async {
    final activeResolutions = await _resolutionRepository.getByStatuses({
      ResolutionStatus.active,
    });
    final sources = <ResolutionSourceData>[];
    for (final resolution in activeResolutions) {
      final schedules = await _resolutionRepository.getSchedules(resolution.id);
      final pauses = await _resolutionRepository.getPauseHistory(resolution.id);
      sources.add((
        resolution: resolution,
        schedules: schedules,
        pauseHistory: pauses,
      ));
    }
    return sources;
  }

  Future<
    ({
      List<ResolutionSchedule> schedules,
      List<ResolutionPauseRecord> pauseHistory,
    })
  >
  loadResolutionInputs({
    required Resolution resolution,
    ResolutionSchedule? fallbackSchedule,
  }) async {
    final persistedSchedules = await _resolutionRepository.getSchedules(
      resolution.id,
    );
    final schedules = persistedSchedules.isNotEmpty
        ? persistedSchedules
        : (fallbackSchedule != null
              ? [fallbackSchedule]
              : const <ResolutionSchedule>[]);
    final pauseHistory = await _resolutionRepository.getPauseHistory(
      resolution.id,
    );
    return (schedules: schedules, pauseHistory: pauseHistory);
  }

  Future<HabitSyncInputs> loadHabitSyncInputs() async {
    final inactiveHabits = await _habitRepository.getByStatuses({
      HabitStatus.paused,
      HabitStatus.archived,
    });
    final activeHabits = await _habitRepository.getActiveHabits();
    final activeIds = activeHabits.map((h) => h.id).toSet();
    final pausesByHabit = await _habitRepository.getPauseHistoryForHabits(
      activeIds,
    );
    return (
      activeHabits: activeHabits,
      inactiveHabits: inactiveHabits,
      pausesByHabit: pausesByHabit,
    );
  }

  Future<List<HabitPauseRecord>> loadHabitPauses(String habitId) =>
      _habitRepository.getPauseHistory(habitId);
}
