import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../entities/target_progress_entry.dart';
import '../exceptions/domain_exceptions.dart';
import '../repositories/resolution_repository.dart';

/// Records manual target progress, syncs activity-linked progress, and reverses
/// target entries while preserving full log history.
final class RecordTargetProgress {
  const RecordTargetProgress({
    required ResolutionRepository repository,
    required AppClock clock,
    required String Function() idGenerator,
  }) : _repository = repository,
       _clock = clock,
       _idGenerator = idGenerator;

  final ResolutionRepository _repository;
  final AppClock _clock;
  final String Function() _idGenerator;

  Future<double> logManual({
    required String resolutionId,
    required double deltaValue,
    LocalDate? loggedLocalDate,
    String? note,
  }) async {
    if (deltaValue <= 0) {
      throw const DomainValidationException(
        'Manual target progress delta must be greater than zero.',
      );
    }
    final existing = await _repository.getById(resolutionId);
    if (existing == null) {
      throw ResolutionNotFoundException('Resolution $resolutionId not found.');
    }

    final entry = TargetProgressEntry(
      id: _idGenerator(),
      resolutionId: resolutionId,
      deltaValue: deltaValue,
      sourceType: ProgressSourceType.manual,
      loggedLocalDate: loggedLocalDate ?? _clock.todayLocal(),
      note: note?.trim(),
      createdAtUtcMillis: _clock.nowUtc().millisecondsSinceEpoch,
    );
    return _repository.recordTargetProgress(entry);
  }

  Future<double> syncFromActivity({
    required String resolutionId,
    required String activityLogId,
    required double deltaValue,
    required LocalDate loggedLocalDate,
    String? note,
    List<String> priorTaskActivityLogIds = const [],
  }) async {
    if (deltaValue < 0) {
      throw const DomainValidationException(
        'Activity target progress delta cannot be negative.',
      );
    }
    return _repository.syncActivityTargetProgress(
      entryId: _idGenerator(),
      resolutionId: resolutionId,
      activityLogId: activityLogId,
      deltaValue: deltaValue,
      loggedLocalDate: loggedLocalDate,
      nowUtcMillis: _clock.nowUtc().millisecondsSinceEpoch,
      note: note?.trim(),
      priorTaskActivityLogIds: priorTaskActivityLogIds,
    );
  }

  Future<double> reverseEntry({required String entryId, String? note}) {
    return _repository.reverseTargetProgressEntry(
      entryId: entryId,
      reversalId: _idGenerator(),
      loggedLocalDate: _clock.todayLocal(),
      nowUtcMillis: _clock.nowUtc().millisecondsSinceEpoch,
      note: note?.trim(),
    );
  }
}
